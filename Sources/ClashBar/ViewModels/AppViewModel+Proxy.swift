import AppKit

@MainActor
extension AppViewModel {
    func switchMode(to target: CoreMode) async {
        if !isModeSwitchEnabled || modeSwitchInFlight || target == currentMode {
            return
        }
        modeSwitchInFlight = true
        defer { modeSwitchInFlight = false }

        let previous = currentMode
        currentMode = target
        persistEditableSettingsSnapshot()

        do {
            try await self.clientOrThrow()
                .requestNoResponse(.patchConfigs(body: ["mode": .string(target.rawValue)]))
        } catch {
            currentMode = previous
            persistEditableSettingsSnapshot()
            appendLog(
                level: "error",
                message: tr(
                    "log.action.failed",
                    tr("log.action_name.switch_mode", target.rawValue),
                    error.localizedDescription))
        }
    }

    func toggleSystemProxy(_ enabled: Bool) async {
        isProxySyncing = true
        self.systemProxyEnableIntentInFlight = enabled
        self.clearSystemProxyOpenFailureHint()
        defer { isProxySyncing = false }
        defer { self.systemProxyEnableIntentInFlight = false }

        do {
            if enabled {
                let target = try await resolveSystemProxyTargetFromRuntimeConfig()
                try await applySystemProxy(enabled: true, host: target.host, ports: target.ports)
                try await self.applyCurrentSystemProxyExceptionsIfNeeded()
                systemProxyActiveDisplay = self.buildSystemProxyDisplayString(host: target.host, ports: target.ports)
            } else {
                try await applySystemProxy(enabled: false, host: self.controllerHost(), ports: .disabled)
                systemProxyActiveDisplay = nil
            }

            try await self.clientOrThrow()
                .requestNoResponse(.patchConfigs(body: ["mode": .string(currentMode.rawValue)]))

            isSystemProxyEnabled = enabled
            self.clearSystemProxyOpenFailureHint()
            self.systemProxyHelperFailureReason = nil
            self.systemProxyHelperFailureMessage = nil
            if enabled {
                await self.refreshSystemProxyHelperRuntimeSnapshot()
            } else {
                self.resetSystemProxyObservedState()
            }
            let state = enabled ? tr("log.system_proxy.enabled") : tr("log.system_proxy.disabled")
            appendLog(level: "info", message: tr("log.system_proxy.toggled", state))
        } catch {
            appendLog(level: "error", message: tr("log.system_proxy.toggle_failed", systemProxyErrorMessage(error)))
            if enabled {
                self.updateSystemProxyOpenFailureHint(for: error)
            }
            await self.refreshSystemProxyHelperStatus()
            if enabled || self.isSystemProxyEnabled {
                await refreshSystemProxyStatus()
            } else {
                self.resetSystemProxyObservedState()
            }
        }
    }

    func copyProxyCommand() {
        self.copyLocalProxyCommand()
    }

    func copyLocalProxyCommand() {
        self.copyProxyCommand(host: "127.0.0.1")
    }

    func copyManagedEndpointProxyCommand() {
        self.copyProxyCommand(host: self.managedEndpointProxyCommandHost())
    }

    func localProxyCommandTargetDisplay() -> String {
        let ports = currentSystemProxyPortsFromState()
        return self.buildSystemProxyDisplayString(host: "127.0.0.1", ports: ports) ?? "127.0.0.1"
    }

    func localProxyCommandHostDisplay() -> String {
        "127.0.0.1"
    }

    func managedEndpointProxyCommandTargetDisplay() -> String {
        let ports = currentSystemProxyPortsFromState()
        let host = self.managedEndpointProxyCommandHost()
        return self.buildSystemProxyDisplayString(host: host, ports: ports) ?? host
    }

    func managedEndpointProxyCommandHostDisplay() -> String {
        self.managedEndpointProxyCommandHost()
    }

    private func copyProxyCommand(host: String) {
        let ports = currentSystemProxyPortsFromState()
        let httpPort = ports.httpPort ?? ports.socksPort ?? effectiveMixedPort()
        let socksPort = ports.socksPort ?? ports.httpPort ?? httpPort
        let trimmedHost = host.trimmingCharacters(in: .whitespacesAndNewlines)
        let formattedHost = (trimmedHost.contains(":") && !trimmedHost.hasPrefix("[")) ? "[\(trimmedHost)]" :
            trimmedHost
        let script = "export https_proxy=http://\(formattedHost):\(httpPort) "
            + "http_proxy=http://\(formattedHost):\(httpPort) "
            + "all_proxy=socks5://\(formattedHost):\(socksPort)"
        copyTextToPasteboard(script)
        appendLog(level: "info", message: tr("log.proxy_export.copied"))
        self.statusItemBanner = StatusItemBanner(
            symbolName: "doc.on.clipboard.fill",
            title: tr("ui.banner.copied.title"),
            primaryDetail: "\(host):\(httpPort)",
            secondaryDetail: nil)
    }

    func switchProxy(group: String, target: String) async {
        let controllerAtStart = self.controller
        let previous = self.proxyGroups.first { $0.name == group }?.now
        let switched = await runNoResponseAction(tr("log.action_name.switch_proxy", group, target)) {
            do {
                try await self.clientOrThrow().requestNoResponse(.switchProxy(name: group, target: target))
            } catch let error as URLError where error.code == .timedOut {
                // A timeout does not mean the core rejected the switch; it may have applied it
                // after a slow re-test. Go by the group's actual selection instead.
                await self.refreshProxyGroups()
                guard self.proxyGroups.first(where: { $0.name == group })?.now == target else { throw error }
                return
            }
            await self.refreshProxyGroups()
        }
        guard switched, self.closeConnectionsOnProxySwitch else { return }

        // Close against what the core actually selected: url-test and fallback groups can keep their
        // current node when the requested one is dead. If the refreshed selection still equals the
        // pre-switch one, either nothing changed or the refresh failed; skipping is safe both ways.
        let selection = self.proxyGroups.first { $0.name == group }?.now ?? target
        guard selection == target || selection != previous else { return }

        await self.closeConnections(through: group, notOn: selection, controller: controllerAtStart)

        // mihomo lists a connection only once its dial succeeds, so connections that were still
        // dialing the old node at switch time show up later. Sweep once more after they settle.
        try? await Task.sleep(nanoseconds: Self.proxySwitchFollowUpSweepDelayNanoseconds)
        guard self.closeConnectionsOnProxySwitch,
              self.proxyGroups.first(where: { $0.name == group })?.now == selection
        else { return }
        await self.closeConnections(through: group, notOn: selection, controller: controllerAtStart)
    }

    private static let proxySwitchFollowUpSweepDelayNanoseconds: UInt64 = 2_000_000_000
    private static let maxConcurrentConnectionCloses = 4

    /// Closes the connections that pass through `group` on a hop other than `selection`, i.e. the
    /// ones still pinned to the previously selected node. Does nothing if the active controller
    /// changed since the switch started, so a machine switch mid-flight never hits the wrong core.
    private func closeConnections(through group: String, notOn selection: String, controller: String) async {
        guard self.controller == controller else { return }
        let actionName = tr("log.action_name.close_group_connections", group)

        let client: MihomoAPIService
        let ids: [String]
        do {
            client = try self.clientOrThrow()
            let snapshot: ConnectionRoutesSnapshot = try await client.request(.connections(interval: nil))
            ids = snapshot.connections
                .filter { $0.isPinned(through: group, toOtherThan: selection) }
                .map(\.id)
        } catch {
            appendLog(level: "error", message: tr("log.action.failed", actionName, error.localizedDescription))
            return
        }
        guard !ids.isEmpty, self.controller == controller else { return }

        await self.runConnectionMutation(actionName: actionName) {
            let failures = await Self.closeConnections(ids, using: client)
            if failures > 0 {
                throw ConnectionCloseError(
                    errorDescription: self.tr("log.connection.close_partial_failure", failures, ids.count))
            }
        }
    }

    /// Closes `ids` with at most `maxConcurrentConnectionCloses` requests in flight, so a large batch
    /// does not queue behind URLSession's per-host limit and time out. Returns the failure count.
    private static func closeConnections(_ ids: [String], using client: MihomoAPIService) async -> Int {
        await withTaskGroup(of: Bool.self) { taskGroup in
            var pending = ids.makeIterator()
            func enqueueNext() {
                guard let id = pending.next() else { return }
                taskGroup.addTask {
                    await (try? client.requestNoResponse(.closeConnection(id: id))) != nil
                }
            }

            for _ in 0..<Self.maxConcurrentConnectionCloses {
                enqueueNext()
            }
            var failures = 0
            while let succeeded = await taskGroup.next() {
                if !succeeded {
                    failures += 1
                }
                enqueueNext()
            }
            return failures
        }
    }

    func refreshGroupLatency(_ group: ProxyGroup) async {
        guard !groupLatencyLoading.contains(group.name) else { return }
        groupLatencyLoading.insert(group.name)
        defer { groupLatencyLoading.remove(group.name) }

        let testURL = group.testUrl?.trimmedNonEmpty ?? defaultHealthcheckURL
        let timeout = group.timeout.flatMap { $0 > 0 ? $0 : nil } ?? defaultHealthcheckTimeoutMilliseconds
        await runRefresh {
            do {
                let response: GroupDelayMeasurement = try await self.clientOrThrow().request(
                    .groupDelay(name: group.name, url: testURL, timeout: timeout))
                self.applyMeasuredNodeDelays(Self.groupDelayResult(members: group.all, measured: response.values))
            } catch let APIError.statusCode(code, _) where Self.delayTestFailureStatusCodes.contains(code) {
                // Every member failed the test: record them all as timeouts.
                self.applyMeasuredNodeDelays(Self.groupDelayResult(members: group.all, measured: [:]))
            }
        }
    }

    /// mihomo's group delay endpoint only reports members that passed the test. Record the
    /// missing ones as timeouts so a failed node never keeps showing its previous latency.
    private static func groupDelayResult(members: [String], measured: [String: Int]) -> [String: Int] {
        var result = measured
        for member in members where result[member] == nil {
            result[member] = 0
        }
        return result
    }

    /// mihomo's group delay test clears and persists away the member pinned by hand in an
    /// auto-select group, so automatic runs pass `skipPinnedGroups` to leave those groups alone.
    func refreshAllGroupLatencies(includeHiddenGroups: Bool = false, skipPinnedGroups: Bool = false) async {
        guard !self.isTestingAllGroupLatencies else { return }
        self.isTestingAllGroupLatencies = true
        defer { self.isTestingAllGroupLatencies = false }

        let modeScopedGroups = self.currentMode == .global
            ? self.proxyGroups
            : self.proxyGroups.filter { $0.name.caseInsensitiveCompare("GLOBAL") != .orderedSame }
        let groups = modeScopedGroups.filter { group in
            (includeHiddenGroups || group.hidden != true) && !(skipPinnedGroups && group.fixed != nil)
        }
        await withTaskGroup(of: Void.self) { taskGroup in
            for group in groups {
                taskGroup.addTask { [weak self] in
                    await self?.refreshGroupLatency(group)
                }
            }
        }
    }

    /// mihomo rebuilds url-test groups on every core start and config reload, starts each on its
    /// first member, and caches that pick for about 10 seconds. Subscriptions often fill that slot
    /// with a notice node, so connections fail until the cache expires. Testing the group resets
    /// the cache and reselects from measured delays. Pinned groups are skipped because the test
    /// would also clear the pin.
    func retestAutoSelectGroupsAfterReload(skipVisibleGroups: Bool) async {
        let groups = self.proxyGroups.filter { group in
            guard group.type?.caseInsensitiveCompare("URLTest") == .orderedSame, group.fixed == nil else {
                return false
            }
            return !(skipVisibleGroups && group.hidden != true)
        }
        guard !groups.isEmpty else { return }
        await withTaskGroup(of: Void.self) { taskGroup in
            for group in groups {
                taskGroup.addTask { [weak self] in
                    await self?.refreshGroupLatency(group)
                }
            }
        }
    }

    /// True while `node` is being measured, either on its own or as a member of any group test
    /// in flight, so its row can mark the shown latency as the previous result.
    func isProxyLatencyTesting(group: String, node: String) -> Bool {
        if self.proxyLatencyTesting.contains(ProxyLatencyTestKey(group: group, node: node)) {
            return true
        }
        guard !self.groupLatencyLoading.isEmpty else { return false }
        // Fast path: the row's own group is being tested (the row is one of its members).
        if self.groupLatencyLoading.contains(group) {
            return true
        }
        return self.proxyGroups.contains { candidate in
            self.groupLatencyLoading.contains(candidate.name) && candidate.all.contains(node)
        }
    }

    func refreshProxyLatency(group: String, node: String) async {
        let key = ProxyLatencyTestKey(group: group, node: node)
        guard !self.proxyLatencyTesting.contains(key) else { return }

        self.proxyLatencyTesting.insert(key)
        defer { self.proxyLatencyTesting.remove(key) }

        let proxyGroup = self.proxyGroups.first { $0.name == group }
        let provider = self.subscriptionProvider(containing: node)
        let testURL = proxyGroup?.testUrl?.trimmedNonEmpty
            ?? provider?.detail.testUrl?.trimmedNonEmpty
            ?? defaultHealthcheckURL
        let timeout = proxyGroup?.timeout.flatMap { $0 > 0 ? $0 : nil }
            ?? provider?.detail.timeout.flatMap { $0 > 0 ? $0 : nil }
            ?? defaultHealthcheckTimeoutMilliseconds

        // mihomo's /proxies only lists config-level proxies and groups; nodes that come from a
        // subscription provider return 404 there and must be tested through the provider.
        let endpoint: Endpoint = if let provider {
            .proxyProviderProxyHealthcheck(provider: provider.name, proxy: node, url: testURL, timeout: timeout)
        } else {
            .proxyDelay(name: node, url: testURL, timeout: timeout)
        }

        await runRefresh {
            do {
                let response: DelayMeasurement = try await self.clientOrThrow().request(endpoint)
                guard let value = response.value else { return }
                self.applyMeasuredNodeDelays([node: value])
            } catch let APIError.statusCode(code, _) where Self.delayTestFailureStatusCodes.contains(code) {
                // The node itself failed the test (unreachable or timed out): show it as a
                // timeout instead of treating the controller as unhealthy.
                self.applyMeasuredNodeDelays([node: 0])
            }
        }
    }

    /// mihomo answers 503 when the delay test fails and 504 when it times out.
    private static let delayTestFailureStatusCodes: Set<Int> = [503, 504]

    /// The remote subscription provider that supplies `node`, if any. The built-in "default"
    /// provider (vehicle type Compatible) wraps config-level proxies, which /proxies already serves.
    private func subscriptionProvider(containing node: String) -> (name: String, detail: ProviderDetail)? {
        for (name, detail) in self.proxyProvidersDetail.sorted(by: { $0.key < $1.key }) {
            guard detail.vehicleType?.caseInsensitiveCompare("Compatible") != .orderedSame else { continue }
            if detail.proxies?.contains(where: { $0.name == node }) == true {
                return (name, detail)
            }
        }
        return nil
    }

    private func applyMeasuredNodeDelays(_ delays: [String: Int]) {
        guard !delays.isEmpty else { return }

        var samples = self.proxyDelaySamples
        for (name, delay) in delays {
            var series = samples[name] ?? []
            series.append(delay)
            if series.count > ProxyDelayHistory.limit {
                series = Array(series.suffix(ProxyDelayHistory.limit))
            }
            samples[name] = series
        }
        self.proxyDelaySamples = samples
    }

    func delayText(group: String, node: String, fallbackToGroupHistory: Bool = false) -> String {
        guard let value = delayValue(
            group: group,
            node: node,
            fallbackToGroupHistory: fallbackToGroupHistory)
        else { return tr("ui.common.unknown") }
        if value == 0 {
            return tr("ui.common.timeout")
        }
        return tr("ui.common.latency_ms", value)
    }

    func delayValue(group: String, node: String, fallbackToGroupHistory: Bool = false) -> Int? {
        self.delaySamples(group: group, node: node, fallbackToGroupHistory: fallbackToGroupHistory).last
    }

    func delaySamples(group: String, node: String, fallbackToGroupHistory: Bool = false) -> [Int] {
        for name in self.proxySelectionChain(startingAt: node).reversed() {
            if let samples = self.proxyDelaySamples[name], !samples.isEmpty {
                return samples
            }
        }
        if fallbackToGroupHistory {
            for name in self.proxySelectionChain(startingAt: group).reversed() {
                if let samples = self.proxyDelaySamples[name], !samples.isEmpty {
                    return samples
                }
            }
        }
        return []
    }

    private func proxySelectionChain(startingAt start: String) -> [String] {
        var chain: [String] = []
        var current = start
        var seen = Set<String>()
        while seen.insert(current).inserted {
            chain.append(current)
            guard let nested = self.proxyStore.proxyGroupsByName[current],
                  !nested.all.isEmpty,
                  let next = nested.now?.trimmedNonEmpty
            else {
                break
            }
            current = next
        }
        return chain
    }

    func controllerHost() -> String {
        guard let host = controllerHost(from: controller), !host.isEmpty else {
            return "127.0.0.1"
        }
        return host
    }

    private func managedEndpointProxyCommandHost() -> String {
        guard !self.isRemoteTarget else {
            return self.controllerHost()
        }

        let configuredHost = self.controllerHost(from: self.localExternalControllerDisplay) ?? self.controllerHost()
        guard self.settingsAllowLan, self.shouldUseCurrentDeviceIPv4ForProxyCommand(host: configuredHost) else {
            return configuredHost
        }

        return DeviceIPv4AddressResolver.currentAddress() ?? self.controllerHost()
    }

    private func shouldUseCurrentDeviceIPv4ForProxyCommand(host: String) -> Bool {
        switch host.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "", "localhost", "127.0.0.1", "::1", "0.0.0.0", "::", "0:0:0:0:0:0:0:0":
            true
        default:
            false
        }
    }

    func buildSystemProxyDisplayString(host: String, ports: SystemProxyPorts) -> String? {
        guard let port = ports.primaryPort, port > 0 else { return nil }
        let trimmedHost = host.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmedHost.contains(":"), !trimmedHost.hasPrefix("[") {
            return "[\(trimmedHost)]:\(port)"
        }
        return "\(trimmedHost):\(port)"
    }

    func makeControllerUIURL(
        _ controller: String,
        secret: String? = nil,
        hasConfiguredExternalUI: Bool? = nil,
        externalUIName: String? = nil) -> String
    {
        let resolvedSecret = secret ?? self.controllerSecret
        let resolvedHasConfiguredExternalUI = hasConfiguredExternalUI ?? self.hasConfiguredExternalUI
        let resolvedExternalUIName = externalUIName ?? self.configuredExternalUIName

        if resolvedHasConfiguredExternalUI {
            return self.configuredControllerUIURL(controller, externalUIName: resolvedExternalUIName)
        }
        return self.metaCubeXDSetupURL(controller, secret: resolvedSecret)
    }

    func openControllerWebUI() {
        guard let url = URL(string: self.controllerUIURL) else { return }
        _ = NSWorkspace.shared.open(url)
    }

    private func configuredControllerUIURL(_ controller: String, externalUIName: String?) -> String {
        guard var components = URLComponents(string: self.normalizedControllerAddress(controller)) else {
            return "\(self.normalizedControllerAddress(controller))/ui"
        }

        var path = "/ui"
        if let externalUIName = externalUIName?.trimmedNonEmpty {
            path += "/\(self.encodedURLPathComponent(externalUIName))"
        }
        components.path = path
        components.query = nil
        components.fragment = nil
        return components.string ?? "\(self.normalizedControllerAddress(controller))\(path)"
    }

    private func metaCubeXDSetupURL(_ controller: String, secret: String?) -> String {
        let controllerComponents = URLComponents(string: self.normalizedControllerAddress(controller))
        let usesHTTPS = controllerComponents?.scheme?.lowercased() == "https"
        let host = controllerComponents?.host?.trimmedNonEmpty ?? "127.0.0.1"
        let port = controllerComponents?.port ?? (usesHTTPS ? 443 : 80)

        var fragmentComponents = URLComponents()
        fragmentComponents.path = "/setup"
        fragmentComponents.queryItems = [
            URLQueryItem(name: "http", value: usesHTTPS ? "false" : "true"),
            URLQueryItem(name: "hostname", value: host),
            URLQueryItem(name: "port", value: String(port)),
            URLQueryItem(name: "secret", value: secret?.trimmed ?? ""),
        ]

        var components = URLComponents(string: "https://metacubex.github.io/metacubexd/")!
        components.fragment = fragmentComponents.string
        return components.string ?? "https://metacubex.github.io/metacubexd/#/setup"
    }

    private func encodedURLPathComponent(_ value: String) -> String {
        let allowedCharacters = CharacterSet.urlPathAllowed.subtracting(CharacterSet(charactersIn: "/"))
        return value.addingPercentEncoding(withAllowedCharacters: allowedCharacters) ?? value
    }
}

extension AppViewModel {
    func resolvedConnectionHost(for connection: ConnectionSummary) -> String? {
        let host = connection.metadata?.host?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if !host.isEmpty {
            return host
        }

        let destinationIP = connection.metadata?.destinationIP?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if !destinationIP.isEmpty {
            return destinationIP
        }
        return nil
    }

    func copyConnectionHost(_ host: String) {
        self.copyAndLog(host, message: tr("log.connection.copy_host", host))
    }

    func copyProxyNodeServer(_ server: String) {
        self.copyAndLog(server, message: tr("log.proxy.copy_node_server", server))
    }

    func copyConnectionID(_ id: String) {
        self.copyAndLog(id, message: tr("log.connection.copy_id", id))
    }

    func copyLogMessage(_ log: AppErrorLogEntry) {
        self.copyAndLog(log.message, message: tr("log.logs.copied_message"))
    }

    func copyLogEntry(_ log: AppErrorLogEntry) {
        self.copyAndLog(self.formattedLogEntry(log), message: tr("log.logs.copied_entry"))
    }

    func copyTextToPasteboard(_ text: String) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(text, forType: .string)
    }

    func formattedLogEntry(_ log: AppErrorLogEntry) -> String {
        let source = log.source.rawValue.uppercased()
        return "[\(ValueFormatter.dateTime(log.timestamp))] [\(source)] [\(log.level.uppercased())] \(log.message)"
    }

    private func copyAndLog(_ text: String, message: String) {
        self.copyTextToPasteboard(text)
        appendLog(level: "info", message: message)
    }
}

extension AppViewModel {
    func closeAllConnections() async {
        await self.runConnectionMutation(
            actionName: tr("log.action_name.close_all_connections"),
            operation: {
                try await self.clientOrThrow().requestNoResponse(.closeAllConnections)
            })
    }

    func closeConnection(id: String) async {
        await self.runConnectionMutation(
            actionName: tr("log.action_name.close_connection", id),
            operation: {
                try await self.clientOrThrow().requestNoResponse(.closeConnection(id: id))
            })
    }

    func copyAllLogs() {
        self.flushPendingMihomoLogsIfNeeded()
        let content = errorLogs
            .map(self.formattedLogEntry)
            .joined(separator: "\n")

        self.copyTextToPasteboard(content)
        appendLog(level: "info", message: tr("log.logs.copied_all", errorLogs.count))
    }

    private func runConnectionMutation(actionName: String, operation: @escaping () async throws -> Void) async {
        await runNoResponseAction(actionName) {
            try await operation()
            // A live connections stream reports the change on its next tick; only start one if
            // none is running, instead of tearing down and reopening the WebSocket.
            if self.webSocketTask(for: .connections) == nil {
                await self.refreshConnections()
            }
        }
    }
}

private struct ConnectionCloseError: LocalizedError {
    let errorDescription: String?
}
