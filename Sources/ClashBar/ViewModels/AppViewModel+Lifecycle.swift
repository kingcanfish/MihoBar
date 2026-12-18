import AppKit
import Foundation

@MainActor
extension AppViewModel {
    private struct CoreBootstrapOptions {
        let overlaySyncingKey: String
        let providerTrigger: ProviderRefreshTrigger
        let refreshProxyGroupsAfterBootstrap: Bool
        let refreshSystemProxyBeforeOverlay: Bool
        let refreshSystemProxyAfterBootstrap: Bool
        let autoTestGroupLatencies: Bool
    }

    private enum CoreTransitionKind {
        case stop
        case restart
    }

    func startCore(trigger: StartTrigger = .manual) async {
        guard !self.isRemoteTarget, !isCoreActionProcessing else { return }
        if trigger == .manual {
            shouldResumeCoreAfterNetworkRecovery = false
        }
        coreActionState = .starting
        defer { coreActionState = .idle }
        var settingsOverlay = currentEditableSettingsSnapshot()
        settingsOverlay = self.overlayApplyingPendingCoreFeatureRecovery(settingsOverlay)
        preserveLocalSettingsOnNextSync = true
        do {
            guard let configPath = await resolveSelectedConfigPath() else {
                let message = tr("log.start.no_config")
                self.reportCoreStartFailure(message: message, trigger: trigger, markFailedOnManual: false)
                return
            }

            settingsOverlay = try await prepareTunOverlayForCoreStartup(settingsOverlay)

            guard await self.validateConfigBeforeCoreLaunch(configPath: configPath) else {
                preserveLocalSettingsOnNextSync = false
                if trigger == .auto {
                    let fileName = URL(fileURLWithPath: configPath).lastPathComponent
                    startupErrorMessage = tr("app.config.validation_failed.startup", fileName)
                    statusText = "Stopped"
                    apiStatus = .unknown
                } else {
                    statusText = "Failed"
                    apiStatus = .failed
                }
                return
            }

            let launchController = applyExternalControllerFromSelectedConfigFile(configPath: configPath)
            statusText = "Starting"
            _ = try await self.processManager.start(configPath: configPath, controller: launchController)

            await self.completeCoreBootstrap(
                configPath: configPath,
                settingsOverlay: settingsOverlay,
                options: CoreBootstrapOptions(
                    overlaySyncingKey: "start-overlay",
                    providerTrigger: .start,
                    refreshProxyGroupsAfterBootstrap: false,
                    refreshSystemProxyBeforeOverlay: true,
                    refreshSystemProxyAfterBootstrap: false,
                    autoTestGroupLatencies: true))
        } catch {
            preserveLocalSettingsOnNextSync = false
            let message = tr("log.start.failed", self.coreErrorMessage(error))
            self.reportCoreStartFailure(message: message, trigger: trigger, markFailedOnManual: true)
        }
    }

    private func reportCoreStartFailure(message: String, trigger: StartTrigger, markFailedOnManual: Bool) {
        self.appendLog(level: "error", message: message)
        self.presentCoreFailureAlert(
            title: self.tr("app.core.alert.start_failed.title"),
            message: message,
            dedupeKey: "core-start-failed")
        if trigger == .auto {
            self.startupErrorMessage = message
            self.statusText = "Stopped"
            self.apiStatus = .unknown
        } else if markFailedOnManual {
            self.statusText = "Failed"
            self.apiStatus = .failed
        }
    }

    func stopCore(trigger: StopTrigger = .manual) async {
        guard !self.isRemoteTarget, !isCoreActionProcessing else { return }
        if trigger == .manual {
            shouldResumeCoreAfterNetworkRecovery = false
        }
        let recoverySnapshotBeforeStop = self.currentCoreFeatureRecoverySnapshot()
        coreActionState = .stopping
        defer { coreActionState = .idle }
        await self.prepareCoreFeatureRecoveryBeforeCoreTransition(
            fallbackRecovery: recoverySnapshotBeforeStop,
            transitionKind: .stop,
            disableRuntimeTunBeforeStop: trigger == .networkLoss)
        self.cancelDeferredEditableSettingsOverlaySync()
        cancelProviderRefresh(reason: "stop requested")
        await self.ensurePrivilegedHelperReadyForCoreTerminationIfNeeded()
        await self.processManager.stop()
        cancelPolling()
        statusText = "Stopped"
        apiStatus = .unknown
        clearProxyPresentation()
        resetTrafficPresentation()
    }

    func restartCore(trigger: ProviderRefreshTrigger = .restart) async {
        guard !self.isRemoteTarget, !isCoreActionProcessing else { return }
        coreActionState = .restarting
        defer { coreActionState = .idle }
        preserveLocalSettingsOnNextSync = true
        cancelProviderRefresh(reason: "restart requested")
        do {
            guard let configPath = await resolveSelectedConfigPath() else {
                self.reportCoreRestartFailure(message: tr("log.start.no_config"))
                return
            }

            guard await self.validateConfigBeforeCoreLaunch(configPath: configPath) else {
                preserveLocalSettingsOnNextSync = false
                return
            }

            let launchController = applyExternalControllerFromSelectedConfigFile(configPath: configPath)
            let recoverySnapshotBeforeRestart = self.currentCoreFeatureRecoverySnapshot()
            await self.prepareCoreFeatureRecoveryBeforeCoreTransition(
                fallbackRecovery: recoverySnapshotBeforeRestart,
                transitionKind: .restart,
                disableRuntimeTunBeforeStop: false)
            let settingsOverlay = self.overlayApplyingPendingCoreFeatureRecovery(currentEditableSettingsSnapshot())
            await self.ensurePrivilegedHelperReadyForCoreTerminationIfNeeded()
            _ = try await self.processManager.restart(configPath: configPath, controller: launchController)
            await self.completeCoreBootstrap(
                configPath: configPath,
                settingsOverlay: settingsOverlay,
                options: CoreBootstrapOptions(
                    overlaySyncingKey: "restart-overlay",
                    providerTrigger: trigger,
                    refreshProxyGroupsAfterBootstrap: true,
                    refreshSystemProxyBeforeOverlay: false,
                    refreshSystemProxyAfterBootstrap: true,
                    autoTestGroupLatencies: false))
        } catch {
            preserveLocalSettingsOnNextSync = false
            self.reportCoreRestartFailure(message: tr("log.restart.failed", self.coreErrorMessage(error)))
        }
    }

    private func reportCoreRestartFailure(message: String) {
        self.appendLog(level: "error", message: message)
        self.presentCoreFailureAlert(
            title: self.tr("app.core.alert.restart_failed.title"),
            message: message,
            dedupeKey: "core-restart-failed")
    }

    func performPrimaryCoreAction() async {
        guard !isCoreActionProcessing else { return }
        if isRuntimeRunning {
            await self.restartCore()
        } else {
            await self.startCore(trigger: .manual)
        }
    }

    /// The language is resolved once per launch, so a change is saved and applied by relaunching
    /// the client. The core keeps running, so connections are not interrupted.
    func setUILanguage(_ language: AppLanguage) {
        guard uiLanguage != language else { return }
        // Let the selection menu close first, so the alert is not raised from inside its click.
        DispatchQueue.main.async {
            self.confirmAndApplyUILanguage(language)
        }
    }

    private func confirmAndApplyUILanguage(_ language: AppLanguage) {
        let response = self.runModalAlert(
            style: .informational,
            message: tr("app.language.restart_required.title"),
            informative: tr("app.language.restart_required.message"),
            buttons: [tr("ui.action.restart_client"), tr("ui.action.cancel")])
        guard response == .alertFirstButtonReturn else { return }

        defaults.set(language.rawValue, forKey: AppLanguage.preferenceKey)
        Task { await self.relaunchClientKeepingCore() }
    }

    func relaunchClientKeepingCore() async {
        Self.scheduleRelaunchAfterExit()
        await self.quitApp(stopCore: false)
    }

    /// Starts a detached shell that waits for this process to exit, then opens the app again.
    private static func scheduleRelaunchAfterExit() {
        let bundleURL = Bundle.main.bundleURL
        let isAppBundle = bundleURL.pathExtension == "app"
        let launchCommand = isAppBundle ? "/usr/bin/open \"$1\"" : "\"$1\" &"
        let target = isAppBundle ? bundleURL.path : (Bundle.main.executablePath ?? CommandLine.arguments[0])

        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/bin/sh")
        process.arguments = [
            "-c",
            "while /bin/kill -0 \(ProcessInfo.processInfo.processIdentifier) 2>/dev/null; do /bin/sleep 0.1; done; "
                + launchCommand,
            "sh",
            target,
        ]
        try? process.run()
    }

    func setAppearanceMode(_ mode: AppAppearanceMode) {
        guard appearanceMode != mode else { return }
        appearanceMode = mode
        defaults.set(mode.rawValue, forKey: appearanceModeKey)
        self.applyAppAppearance()
    }

    func quitApp(stopCore: Bool = true) async {
        self.shouldStopCoreOnTermination = stopCore
        if stopCore {
            await self.ensurePrivilegedHelperReadyForCoreTerminationIfNeeded(allowWhenRemoteTarget: true)
        }
        self.prepareForTermination(recordSystemProxyState: stopCore)
        self.isPanelPresented = false
        for window in NSApplication.shared.windows {
            window.orderOut(nil)
        }
        NSApplication.shared.terminate(nil)
    }

    func shutdownForTermination() {
        let shouldStopCore = self.shouldStopCoreOnTermination
        self.prepareForTermination(recordSystemProxyState: shouldStopCore)
        guard shouldStopCore else {
            return
        }
        self.systemProxyService.clearBlocking(timeout: 2.0)
        if self.processManager.isRunning || self.processManager.hasRunningManagedCoreProcess() {
            self.processManager.stopImmediately()
        }
    }

    private func ensurePrivilegedHelperReadyForCoreTerminationIfNeeded(allowWhenRemoteTarget: Bool = false) async {
        guard allowWhenRemoteTarget || !self.isRemoteTarget,
              self.processManager.isRunning || self.processManager.hasRunningManagedCoreProcess() else { return }
        let managedBinaryPath = self.workingDirectoryManager.managedMihomoBinaryURL.path
        guard self.tunPermissionService.hasRequiredPermissions(binaryPath: managedBinaryPath),
              !ProxyHelperInstaller.installedHelperIsCurrent() else { return }

        do {
            try await self.systemProxyService.ensureHelperReadyForCoreControl()
        } catch {
            self.appendLog(level: "warning", message: error.localizedDescription)
        }
    }

    func cancelOwnedTasks() {
        self.shouldResumeCoreAfterNetworkRecovery = false
        self.stopNetworkReachabilityMonitoring()
        self.stopConfigDirectoryMonitoring()
        self.cancelDeferredEditableSettingsOverlaySync()
        self.cancelProviderRefresh(reason: "quit requested")
        self.cancelPolling()
        self.stopRemoteConfigAutoUpdateTask()
        self.stopRemoteConfigMenuRefreshTimer()
        self.streamCoordinator.cancelAll()
        self.remoteMachineStore.stopPeriodicConnectivityChecks()
        self.ssidStrategyApplyTask?.cancel()
        self.ssidStrategyApplyTask = nil
        self.ssidMonitorService.stop()
        self.trafficDecodeTask?.cancel()
        self.trafficDecodeTask = nil
        self.mihomoLogFlushTask?.cancel()
        self.mihomoLogFlushTask = nil
        self.startupRefreshTask?.cancel()
        self.startupRefreshTask = nil
        self.autoStartTask?.cancel()
        self.autoStartTask = nil
        self.proxyProtocolStackLoadTask?.cancel()
        self.proxyProtocolStackLoadTask = nil
        self.proxyPortsAutoSaveTask?.cancel()
        self.proxyPortsAutoSaveTask = nil
        self.settingsFeedbackClearTask?.cancel()
        self.settingsFeedbackClearTask = nil
        self.coreUpgradeFeedbackClearTask?.cancel()
        self.coreUpgradeFeedbackClearTask = nil
        self.geoUpdateFeedbackClearTask?.cancel()
        self.geoUpdateFeedbackClearTask = nil
    }

    private func prepareForTermination(recordSystemProxyState: Bool = true) {
        if recordSystemProxyState {
            self.defaults.set(self.isSystemProxyEnabled, forKey: self.systemProxyEnabledOnQuitKey)
        }
        self.cancelOwnedTasks()
        self.flushPendingMihomoLogsIfNeeded()
        self.clashbarLogStore?.flush()
        self.mihomoLogStore?.flush()
    }

    func applyAppAppearance() {
        let app = NSApplication.shared
        switch appearanceMode {
        case .system:
            app.appearance = nil
        case .light:
            app.appearance = NSAppearance(named: .aqua)
        case .dark:
            app.appearance = NSAppearance(named: .darkAqua)
        }
    }

    func normalizeMode(_ raw: String?) -> CoreMode? {
        guard let raw else { return nil }
        return CoreMode(rawValue: raw.lowercased())
    }

    @discardableResult
    func validateConfigBeforeCoreLaunch(configPath: String) async -> Bool {
        let workingDirectoryURL = WorkingDirectoryManager.workingDirectoryURL(forConfigPath: configPath)
        let preflightAssets = GeoDataService.requiredAssetsForPreflight(
            configPath: configPath,
            workingDirectoryURL: workingDirectoryURL)
        if !preflightAssets.isEmpty {
            _ = await self.downloadMissingGeoAssets(preflightAssets, to: workingDirectoryURL)
        }

        guard let details = await self.configValidationFailureDetails(configPath: configPath) else {
            return true
        }

        if Self.validationFailureLooksGeoRelated(details) {
            let fallbackAssets = GeoDataService.inferredMissingAssets(
                fromValidationDetails: details,
                workingDirectoryURL: workingDirectoryURL)
            if !fallbackAssets.isEmpty,
               await self.downloadMissingGeoAssets(fallbackAssets, to: workingDirectoryURL)
            {
                if let retryDetails = await self.configValidationFailureDetails(configPath: configPath) {
                    self.handleConfigValidationFailure(configPath: configPath, details: retryDetails)
                    return false
                }
                return true
            }
        }

        self.handleConfigValidationFailure(configPath: configPath, details: details)
        return false
    }

    private func downloadMissingGeoAssets(_ assets: [GeoDataAsset], to workingDirectoryURL: URL) async -> Bool {
        var downloadedAny = false
        for asset in assets {
            self.appendLog(level: "info", message: self.tr("log.geo.mirror_downloading", asset.fileName))
            if let sourceURL = await GeoDataService.downloadAsset(asset, to: workingDirectoryURL) {
                downloadedAny = true
                let host = sourceURL.host ?? sourceURL.absoluteString
                self.appendLog(level: "info", message: self.tr("log.geo.mirror_downloaded", asset.fileName, host))
            } else {
                self.appendLog(level: "warning", message: self.tr("log.geo.mirror_failed", asset.fileName))
            }
        }
        return downloadedAny
    }

    func configValidationFailureDetails(configPath: String) async -> String? {
        do {
            try await self.processManager.validateConfig(configPath: configPath)
            return nil
        } catch {
            let detailsRaw = self.coreErrorMessage(error).trimmingCharacters(in: .whitespacesAndNewlines)
            return detailsRaw.isEmpty ? tr("ui.common.unknown") : detailsRaw
        }
    }

    func handleConfigValidationFailure(configPath: String, details: String) {
        let fileName = URL(fileURLWithPath: configPath).lastPathComponent
        appendLog(level: "error", message: tr("log.config.validate_failed", fileName, details))
        self.presentConfigValidationFailedAlert(fileName: fileName, details: details)
    }

    func restartCoreIfNeededForConfigSwitch(previousPath: String?, nextPath: String?) async {
        guard let nextPath, previousPath != nextPath, processManager.isRunning else { return }

        pendingConfigSwitchOverlaySettings = currentEditableSettingsSnapshot()
        preserveLocalSettingsOnNextSync = true
        clearProxyPresentation()
        appendLog(level: "info", message: tr("log.config.changed_restart"))
        cancelProviderRefresh(reason: "config switch requested")
        await self.restartCore(trigger: .configSwitch)
        await applyPendingConfigSwitchSettingsOverlayIfNeeded()
    }

    func refreshProxyGroupsAfterRestart() async {
        for _ in 0..<8 {
            await refreshProxyGroups()
            if apiStatus == .healthy {
                return
            }
            try? await Task.sleep(nanoseconds: 400_000_000)
        }
    }

    func attemptAutoStartIfNeeded() async {
        if didAttemptAutoStart {
            return
        }
        didAttemptAutoStart = true
        await self.startCore(trigger: .auto)
    }

    private func completeCoreBootstrap(
        configPath: String,
        settingsOverlay: EditableSettingsSnapshot,
        options: CoreBootstrapOptions) async
    {
        statusText = "Running"
        apiStatus = .healthy
        resetTrafficPresentation()
        ensureAPIClient()
        startPolling()
        await refreshFromAPI(includeSlowCalls: true)

        await self.syncEditableSettingsOverlayForCoreBootstrap(
            settingsOverlay,
            syncingKey: options.overlaySyncingKey)
        await validateTunPermissionsOnStartup()
        await ensureTunStackOnStartupIfNeeded()
        await self.verifyTunAfterOverlayIfNeeded(overlay: settingsOverlay)
        enqueueProviderRefresh(trigger: options.providerTrigger)

        if options.refreshProxyGroupsAfterBootstrap {
            await self.refreshProxyGroupsAfterRestart()
        }

        scheduleSystemProxyStartupPostflight(
            refreshStatusBeforeOverlay: options.refreshSystemProxyBeforeOverlay,
            refreshStatusAfterBootstrap: options.refreshSystemProxyAfterBootstrap)

        defaults.set(configPath, forKey: lastSuccessfulConfigPathKey)
        startupErrorMessage = nil
        await self.restoreCoreFeaturesAfterStartupIfNeeded()
        enforceNetworkManagedCorePolicyIfNeeded()

        if options.autoTestGroupLatencies {
            Task { [weak self] in
                await self?.refreshAllGroupLatencies(skipPinnedGroups: true)
            }
        }
        // The full test above already covers visible groups on start.
        let skipVisibleAutoSelectGroups = options.autoTestGroupLatencies
        Task { [weak self] in
            await self?.retestAutoSelectGroupsAfterReload(skipVisibleGroups: skipVisibleAutoSelectGroups)
        }
    }

    private func overlayApplyingPendingCoreFeatureRecovery(_ overlay: EditableSettingsSnapshot)
        -> EditableSettingsSnapshot
    {
        guard let recovery = self.pendingCoreFeatureRecoveryState, recovery.tunEnabled else { return overlay }
        return overlay.withTunEnabled(true)
    }

    private func currentCoreFeatureRecoverySnapshot() -> CoreFeatureRecoveryState {
        self.mergeCoreFeatureRecoveryStates(
            CoreFeatureRecoveryState(
                systemProxyEnabled: self.isSystemProxyEnabled,
                tunEnabled: self.isTunEnabled),
            self.pendingCoreFeatureRecoveryState)
    }

    private func mergeCoreFeatureRecoveryStates(
        _ first: CoreFeatureRecoveryState?,
        _ second: CoreFeatureRecoveryState?) -> CoreFeatureRecoveryState
    {
        CoreFeatureRecoveryState(
            systemProxyEnabled: (first?.systemProxyEnabled ?? false) || (second?.systemProxyEnabled ?? false),
            tunEnabled: (first?.tunEnabled ?? false) || (second?.tunEnabled ?? false))
    }

    private func prepareCoreFeatureRecoveryBeforeCoreTransition(
        fallbackRecovery: CoreFeatureRecoveryState,
        transitionKind: CoreTransitionKind,
        disableRuntimeTunBeforeStop: Bool) async
    {
        let runtimeRunningBeforeTransition = self.isRuntimeRunning
        let capturedRecovery = CoreFeatureRecoveryState(
            systemProxyEnabled: runtimeRunningBeforeTransition && self.isSystemProxyEnabled,
            tunEnabled: runtimeRunningBeforeTransition && self.isTunEnabled)

        let baseRecovery: CoreFeatureRecoveryState = if capturedRecovery.shouldRecoverAnyFeature {
            capturedRecovery
        } else {
            fallbackRecovery
        }

        let recovery = self.mergeCoreFeatureRecoveryStates(baseRecovery, self.pendingCoreFeatureRecoveryState)
        self.pendingCoreFeatureRecoveryState = recovery.shouldRecoverAnyFeature ? recovery : nil

        if runtimeRunningBeforeTransition, recovery.tunEnabled {
            if transitionKind == .stop, disableRuntimeTunBeforeStop {
                do {
                    try await self.applyTunRuntimeChange(enabled: false)
                } catch {
                    self.appendLog(
                        level: "error",
                        message: self.tr("log.tun.toggle_failed", self.tunErrorMessage(error)))
                }
            }
            self.isTunEnabled = false
            self.appendLog(level: "info", message: self.tr("log.tun.toggled", self.tr("log.tun.disabled")))
        }

        guard self.isSystemProxyEnabled else { return }
        self.isProxySyncing = true
        defer { self.isProxySyncing = false }

        do {
            try await self.applySystemProxy(enabled: false, host: self.controllerHost(), ports: .disabled)
            self.isSystemProxyEnabled = false
            self.systemProxyActiveDisplay = nil
            self.clearSystemProxyOpenFailureHint()
            self.appendLog(
                level: "info",
                message: self.tr("log.system_proxy.toggled", self.tr("log.system_proxy.disabled")))
        } catch {
            self.appendLog(
                level: "error",
                message: self.tr("log.system_proxy.toggle_failed", self.systemProxyErrorMessage(error)))
            await self.refreshSystemProxyHelperStatus()
            await self.refreshSystemProxyStatus()
        }
    }

    func seedCoreFeatureRecoveryFromPersistedQuitState() {
        let wasSystemProxyEnabled = defaults.bool(forKey: systemProxyEnabledOnQuitKey)
        defaults.removeObject(forKey: systemProxyEnabledOnQuitKey)
        guard wasSystemProxyEnabled, pendingCoreFeatureRecoveryState == nil else { return }
        pendingCoreFeatureRecoveryState = CoreFeatureRecoveryState(
            systemProxyEnabled: true,
            tunEnabled: false)
    }

    func restoreCoreFeaturesAfterStartupIfNeeded() async {
        guard let recovery = self.pendingCoreFeatureRecoveryState else { return }
        guard recovery.shouldRecoverAnyFeature else {
            self.pendingCoreFeatureRecoveryState = nil
            return
        }
        guard self.isRuntimeRunning else { return }

        if self.networkReachabilityStatus == .offline {
            return
        }

        var remainingSystemProxyRecovery = recovery.systemProxyEnabled
        var remainingTunRecovery = recovery.tunEnabled

        if recovery.tunEnabled {
            var tunRestored = false
            do {
                let runtimeConfig = try await self.fetchRuntimeConfigSnapshot()
                if runtimeConfig.tunEnabled != true {
                    try await self.patchTunConfig(enable: true)
                    try await self.verifyTunRuntimeState(expectedEnabled: true)
                    tunRestored = true
                } else if self.isTunEnabled {
                    tunRestored = true
                }
            } catch {
                self.appendLog(
                    level: "error",
                    message: self.tr("log.tun.toggle_failed", self.tunErrorMessage(error)))
            }

            if tunRestored {
                self.isTunEnabled = true
                self.persistEditableSettingsSnapshot()
                remainingTunRecovery = false
                self.appendLog(level: "info", message: self.tr("log.tun.toggled", self.tr("log.tun.enabled")))
            }
        }

        if recovery.systemProxyEnabled {
            self.isProxySyncing = true
            defer { self.isProxySyncing = false }

            do {
                let target = try await self.resolveSystemProxyTargetFromRuntimeConfig()
                let isAlreadyConfigured = try await self.isSystemProxyConfigured(
                    host: target.host,
                    ports: target.ports)
                if !isAlreadyConfigured {
                    try await self.applySystemProxy(enabled: true, host: target.host, ports: target.ports)
                }
                self.isSystemProxyEnabled = true
                self.clearSystemProxyOpenFailureHint()
                self.systemProxyActiveDisplay = self.buildSystemProxyDisplayString(
                    host: target.host,
                    ports: target.ports)
                remainingSystemProxyRecovery = false
                self.appendLog(
                    level: "info",
                    message: self.tr("log.system_proxy.toggled", self.tr("log.system_proxy.enabled")))
            } catch {
                self.appendLog(
                    level: "error",
                    message: self.tr("log.system_proxy.toggle_failed", self.systemProxyErrorMessage(error)))
                self.updateSystemProxyOpenFailureHint(for: error)
                await self.refreshSystemProxyHelperStatus()
                await self.refreshSystemProxyStatus()
            }
        }

        let remaining = CoreFeatureRecoveryState(
            systemProxyEnabled: remainingSystemProxyRecovery,
            tunEnabled: remainingTunRecovery)
        self.pendingCoreFeatureRecoveryState = remaining.shouldRecoverAnyFeature ? remaining : nil
    }
}
