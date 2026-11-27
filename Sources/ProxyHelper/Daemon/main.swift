import Darwin
import Foundation
import ProxyHelperShared
import Security
import SystemConfiguration

private enum ProxyHelperError: LocalizedError {
    case invalidHost
    case invalidPort
    case invalidCoreBinaryPath
    case coreProcessTerminationFailed(String)
    case missingPreferences
    case missingCurrentSet
    case noEnabledNetworkServices
    case systemConfigurationFailure(action: String, code: Int32, detail: String)

    var errorDescription: String? {
        switch self {
        case .invalidHost:
            "Invalid proxy host"
        case .invalidPort:
            "Invalid proxy port"
        case .invalidCoreBinaryPath:
            "Invalid managed core binary path"
        case let .coreProcessTerminationFailed(detail):
            "Failed to terminate core process: \(detail)"
        case .missingPreferences:
            "Unable to access system network preferences"
        case .missingCurrentSet:
            "Unable to find current network set"
        case .noEnabledNetworkServices:
            "No enabled network services found"
        case let .systemConfigurationFailure(action, _, detail):
            "\(action) failed: \(detail)"
        }
    }
}

private final class SystemProxyConfigurator {
    private struct ProxyEntrySpec {
        let enableKey: String
        let hostKey: String
        let portKey: String
    }

    private static let proxyEntrySpecs: [ProxyEntrySpec] = [
        ProxyEntrySpec(
            enableKey: kSCPropNetProxiesHTTPEnable as String,
            hostKey: kSCPropNetProxiesHTTPProxy as String,
            portKey: kSCPropNetProxiesHTTPPort as String),
        ProxyEntrySpec(
            enableKey: kSCPropNetProxiesHTTPSEnable as String,
            hostKey: kSCPropNetProxiesHTTPSProxy as String,
            portKey: kSCPropNetProxiesHTTPSPort as String),
        ProxyEntrySpec(
            enableKey: kSCPropNetProxiesSOCKSEnable as String,
            hostKey: kSCPropNetProxiesSOCKSProxy as String,
            portKey: kSCPropNetProxiesSOCKSPort as String),
    ]

    func setSystemProxy(host: String, httpPort: Int, httpsPort: Int, socksPort: Int) throws {
        try self.validate(host: host)
        let ports = try validatedPorts(
            httpPort: httpPort,
            httpsPort: httpsPort,
            socksPort: socksPort,
            requiresEnabledProxy: true)

        try withMutableProxyProtocols { protocols in
            for proxyProtocol in protocols {
                var config = self.configuration(for: proxyProtocol)
                let portValues = [ports.httpPort, ports.httpsPort, ports.socksPort]
                for (spec, portValue) in zip(Self.proxyEntrySpecs, portValues) {
                    self.configureProxyEntry(
                        config: &config,
                        spec: spec,
                        host: host,
                        port: portValue)
                }

                guard SCNetworkProtocolSetConfiguration(proxyProtocol, config as CFDictionary) else {
                    throw self.systemConfigurationError(action: "Set proxy configuration")
                }
            }
        }
    }

    func clearSystemProxy() throws {
        try self.withMutableProxyProtocols { protocols in
            for proxyProtocol in protocols {
                var config = self.configuration(for: proxyProtocol)
                for spec in Self.proxyEntrySpecs {
                    self.configureProxyEntry(config: &config, spec: spec, host: "", port: 0)
                }

                guard SCNetworkProtocolSetConfiguration(proxyProtocol, config as CFDictionary) else {
                    throw self.systemConfigurationError(action: "Clear proxy configuration")
                }
            }
        }
    }

    func isSystemProxyEnabled() throws -> Bool {
        let preferences = try makePreferences()
        let protocols = try proxyProtocols(from: preferences)

        for proxyProtocol in protocols {
            let config = self.configuration(for: proxyProtocol)
            if Self.proxyEntrySpecs.contains(where: { isEnabled(config: config, key: $0.enableKey) }) {
                return true
            }
        }

        return false
    }

    func isSystemProxyConfigured(host: String, httpPort: Int, httpsPort: Int, socksPort: Int) throws -> Bool {
        try self.validate(host: host)
        let ports = try validatedPorts(
            httpPort: httpPort,
            httpsPort: httpsPort,
            socksPort: socksPort,
            requiresEnabledProxy: true)

        let preferences = try makePreferences()
        let protocols = try proxyProtocols(from: preferences)
        let expectedPorts = [ports.httpPort, ports.httpsPort, ports.socksPort]

        for proxyProtocol in protocols {
            let config = self.configuration(for: proxyProtocol)
            for (spec, expectedPort) in zip(Self.proxyEntrySpecs, expectedPorts) {
                guard self.proxyMatchesExpectedState(
                    config: config,
                    spec: spec,
                    expectedHost: host,
                    expectedPort: expectedPort)
                else {
                    return false
                }
            }
        }

        return true
    }

    func systemProxyActiveTarget() throws -> (host: String, port: Int)? {
        let preferences = try makePreferences()
        let protocols = try proxyProtocols(from: preferences)

        for proxyProtocol in protocols {
            let config = self.configuration(for: proxyProtocol)
            for spec in Self.proxyEntrySpecs {
                guard self.isEnabled(config: config, key: spec.enableKey) else {
                    continue
                }
                let host = (config[spec.hostKey] as? String)?
                    .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
                guard !host.isEmpty else {
                    continue
                }
                guard let port = self.intValue(config[spec.portKey]), port > 0 else {
                    continue
                }
                return (host: host, port: port)
            }
        }

        return nil
    }

    func systemProxyExceptions() throws -> [String] {
        let preferences = try makePreferences()
        let protocols = try proxyProtocols(from: preferences)
        var aggregated: [String] = []
        var seen: Set<String> = []

        for proxyProtocol in protocols {
            let config = self.configuration(for: proxyProtocol)
            for value in self.exceptionsList(from: config) {
                let key = value.lowercased()
                guard seen.insert(key).inserted else { continue }
                aggregated.append(value)
            }
        }

        return aggregated
    }

    func setSystemProxyExceptions(_ exceptions: [String]) throws {
        let normalized = self.normalizedExceptions(exceptions)

        try self.withMutableProxyProtocols { protocols in
            for proxyProtocol in protocols {
                var config = self.configuration(for: proxyProtocol)
                config[kSCPropNetProxiesExceptionsList as String] = normalized
                config[kSCPropNetProxiesExcludeSimpleHostnames as String] = 0

                guard SCNetworkProtocolSetConfiguration(proxyProtocol, config as CFDictionary) else {
                    throw self.systemConfigurationError(action: "Set proxy exceptions")
                }
            }
        }
    }

    private func validate(host: String) throws {
        let trimmedHost = host.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedHost.isEmpty else {
            throw ProxyHelperError.invalidHost
        }
    }

    private func validatedPorts(
        httpPort: Int,
        httpsPort: Int,
        socksPort: Int,
        requiresEnabledProxy: Bool) throws -> (httpPort: Int, httpsPort: Int, socksPort: Int)
    {
        let httpPort = try validatedPort(httpPort)
        let httpsPort = try validatedPort(httpsPort)
        let socksPort = try validatedPort(socksPort)

        if requiresEnabledProxy, httpPort == 0, httpsPort == 0, socksPort == 0 {
            throw ProxyHelperError.invalidPort
        }

        return (httpPort: httpPort, httpsPort: httpsPort, socksPort: socksPort)
    }

    private func validatedPort(_ value: Int) throws -> Int {
        guard (0...65535).contains(value) else {
            throw ProxyHelperError.invalidPort
        }
        return value
    }

    private func configureProxyEntry(
        config: inout [String: Any],
        spec: ProxyEntrySpec,
        host: String,
        port: Int)
    {
        if port > 0 {
            config[spec.enableKey] = 1
            config[spec.hostKey] = host
            config[spec.portKey] = port
        } else {
            config[spec.enableKey] = 0
            config[spec.hostKey] = ""
            config[spec.portKey] = 0
        }
    }

    private func withMutableProxyProtocols(_ update: ([SCNetworkProtocol]) throws -> Void) throws {
        let preferences = try makePreferences()

        guard SCPreferencesLock(preferences, true) else {
            throw self.systemConfigurationError(action: "Lock system preferences")
        }
        defer { SCPreferencesUnlock(preferences) }

        let protocols = try proxyProtocols(from: preferences)
        try update(protocols)

        guard SCPreferencesCommitChanges(preferences) else {
            throw self.systemConfigurationError(action: "Commit proxy preferences")
        }
        guard SCPreferencesApplyChanges(preferences) else {
            throw self.systemConfigurationError(action: "Apply proxy preferences")
        }
    }

    private func makePreferences() throws -> SCPreferences {
        guard let preferences = SCPreferencesCreate(nil, "com.clashbar.helper" as CFString, nil) else {
            throw ProxyHelperError.missingPreferences
        }
        return preferences
    }

    private func proxyProtocols(from preferences: SCPreferences) throws -> [SCNetworkProtocol] {
        guard let currentSet = SCNetworkSetCopyCurrent(preferences) else {
            throw ProxyHelperError.missingCurrentSet
        }

        guard let services = SCNetworkSetCopyServices(currentSet) as? [SCNetworkService] else {
            throw ProxyHelperError.noEnabledNetworkServices
        }

        let protocols = services.compactMap { service -> SCNetworkProtocol? in
            guard SCNetworkServiceGetEnabled(service) else {
                return nil
            }
            return SCNetworkServiceCopyProtocol(service, kSCNetworkProtocolTypeProxies)
        }

        guard !protocols.isEmpty else {
            throw ProxyHelperError.noEnabledNetworkServices
        }

        return protocols
    }

    private func configuration(for proxyProtocol: SCNetworkProtocol) -> [String: Any] {
        (SCNetworkProtocolGetConfiguration(proxyProtocol) as? [String: Any]) ?? [:]
    }

    private func exceptionsList(from config: [String: Any]) -> [String] {
        let key = kSCPropNetProxiesExceptionsList as String

        if let values = config[key] as? [String] {
            return self.normalizedExceptions(values)
        }

        if let values = config[key] as? [NSString] {
            return self.normalizedExceptions(values.map(String.init))
        }

        if let values = config[key] as? [Any] {
            let strings = values.compactMap { value -> String? in
                if let string = value as? String {
                    return string
                }
                if let string = value as? NSString {
                    return String(string)
                }
                return nil
            }
            return self.normalizedExceptions(strings)
        }

        return []
    }

    private func normalizedExceptions(_ values: [String]) -> [String] {
        var result: [String] = []
        var seen: Set<String> = []

        for value in values {
            let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !trimmed.isEmpty else { continue }
            let key = trimmed.lowercased()
            guard seen.insert(key).inserted else { continue }
            result.append(trimmed)
        }

        return result
    }

    private func isEnabled(config: [String: Any], key: String) -> Bool {
        if let value = config[key] as? NSNumber {
            return value.intValue != 0
        }
        if let value = config[key] as? Int {
            return value != 0
        }
        if let value = config[key] as? Bool {
            return value
        }
        return false
    }

    private func proxyHostAndPortMatch(
        config: [String: Any],
        spec: ProxyEntrySpec,
        expectedHost: String,
        expectedPort: Int) -> Bool
    {
        let currentHost = (config[spec.hostKey] as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased() ?? ""
        let normalizedExpectedHost = expectedHost
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        guard currentHost == normalizedExpectedHost else {
            return false
        }

        return self.intValue(config[spec.portKey]) == expectedPort
    }

    private func proxyMatchesExpectedState(
        config: [String: Any],
        spec: ProxyEntrySpec,
        expectedHost: String,
        expectedPort: Int) -> Bool
    {
        let enabled = self.isEnabled(config: config, key: spec.enableKey)
        if expectedPort == 0 {
            return !enabled
        }
        guard enabled else {
            return false
        }
        return self.proxyHostAndPortMatch(
            config: config,
            spec: spec,
            expectedHost: expectedHost,
            expectedPort: expectedPort)
    }

    private func intValue(_ value: Any?) -> Int? {
        if let intValue = value as? Int {
            return intValue
        }
        if let number = value as? NSNumber {
            return number.intValue
        }
        if let string = value as? String {
            return Int(string)
        }
        return nil
    }

    private func systemConfigurationError(action: String) -> ProxyHelperError {
        let code = SCError()
        let detail = String(cString: SCErrorString(code))
        return .systemConfigurationFailure(action: action, code: code, detail: detail)
    }
}

private enum CoreProcessTerminator {
    private static let allowedRelativeComponents = [
        "Library",
        "Application Support",
        "mihobar",
        "core",
        "mihomo",
    ]

    static func terminate(binaryPath: String, preferredPid: Int32) throws {
        let validatedPath = try self.validateManagedBinaryPath(binaryPath)
        var targetPids: [Int32]
        if preferredPid > 1 {
            // When a specific PID is requested (e.g. a timed-out validation subprocess or tracked child),
            // terminate only that PID after verifying its executable path so other live cores are untouched.
            if self.processPath(for: preferredPid) == validatedPath {
                targetPids = [preferredPid]
            } else {
                return
            }
        } else {
            targetPids = self.findMatchingProcessIDs(binaryPath: validatedPath)
        }

        guard !targetPids.isEmpty else {
            return
        }

        for pid in targetPids {
            _ = Darwin.kill(pid, SIGTERM)
        }

        let gracefulDeadline = Date().addingTimeInterval(2.0)
        while Date() < gracefulDeadline {
            targetPids = targetPids.filter { self.isMatchingProcessAlive($0, expectedPath: validatedPath) }
            if targetPids.isEmpty {
                return
            }
            usleep(50_000)
        }

        for pid in targetPids where self.isMatchingProcessAlive(pid, expectedPath: validatedPath) {
            _ = Darwin.kill(pid, SIGKILL)
        }

        let forceDeadline = Date().addingTimeInterval(0.6)
        while Date() < forceDeadline {
            targetPids = targetPids.filter { self.isMatchingProcessAlive($0, expectedPath: validatedPath) }
            if targetPids.isEmpty {
                return
            }
            usleep(50_000)
        }

        if !targetPids.isEmpty {
            let pidsText = targetPids.map(String.init).joined(separator: ", ")
            throw ProxyHelperError.coreProcessTerminationFailed("Processes still alive: \(pidsText)")
        }
    }

    private static func validateManagedBinaryPath(_ rawPath: String) throws -> String {
        let trimmed = rawPath.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.hasPrefix("/") else {
            throw ProxyHelperError.invalidCoreBinaryPath
        }
        let url = URL(fileURLWithPath: trimmed)
        guard !url.pathComponents.contains("..") else {
            throw ProxyHelperError.invalidCoreBinaryPath
        }
        let resolvedURL = url.standardizedFileURL.resolvingSymlinksInPath()
        let components = resolvedURL.pathComponents
        // Strictly require `/Users/<single-username>/Library/Application Support/mihobar/core/mihomo`.
        guard components.count == 3 + self.allowedRelativeComponents.count,
              components[0] == "/",
              components[1] == "Users",
              !components[2].isEmpty,
              components[2] != ".",
              components[2] != "..",
              Array(components.dropFirst(3)) == self.allowedRelativeComponents
        else {
            throw ProxyHelperError.invalidCoreBinaryPath
        }
        return resolvedURL.path
    }

    private static func findMatchingProcessIDs(binaryPath: String) -> [Int32] {
        let byteCount = proc_listallpids(nil, 0)
        guard byteCount > 0 else { return [] }

        let capacity = Int(byteCount) / MemoryLayout<pid_t>.stride + 64
        var pids = [pid_t](repeating: 0, count: capacity)
        let filledBytes = pids.withUnsafeMutableBufferPointer { buffer in
            proc_listallpids(buffer.baseAddress, Int32(buffer.count * MemoryLayout<pid_t>.stride))
        }
        guard filledBytes > 0 else { return [] }

        let count = Int(filledBytes) / MemoryLayout<pid_t>.stride
        var matches: [Int32] = []
        for index in 0..<min(count, pids.count) {
            let pid = pids[index]
            guard pid > 1 else { continue }
            if self.processPath(for: pid) == binaryPath {
                matches.append(pid)
            }
        }
        return matches
    }

    private static func isMatchingProcessAlive(_ pid: Int32, expectedPath: String) -> Bool {
        guard Darwin.kill(pid, 0) == 0 || errno == EPERM else {
            return false
        }
        return self.processPath(for: pid) == expectedPath
    }

    private static func processPath(for pid: Int32) -> String? {
        var buffer = [UInt8](repeating: 0, count: Int(MAXPATHLEN) * 4)
        let length = proc_pidpath(pid, &buffer, UInt32(buffer.count))
        guard length > 0 else { return nil }
        let raw = String(decoding: buffer.prefix(Int(length)), as: UTF8.self)
        return URL(fileURLWithPath: raw).standardizedFileURL.resolvingSymlinksInPath().path
    }
}

private final class ProxyHelperService: NSObject, ProxyHelperProtocol {
    private let configurator = SystemProxyConfigurator()

    func ping(completion: @escaping (Bool, String?) -> Void) {
        completion(true, nil)
    }

    func setSystemProxy(
        host: String,
        httpPort: Int,
        httpsPort: Int,
        socksPort: Int,
        completion: @escaping (Bool, String?) -> Void)
    {
        do {
            try self.configurator.setSystemProxy(
                host: host,
                httpPort: httpPort,
                httpsPort: httpsPort,
                socksPort: socksPort)
            completion(true, nil)
        } catch {
            completion(false, error.localizedDescription)
        }
    }

    func clearSystemProxy(completion: @escaping (Bool, String?) -> Void) {
        do {
            try self.configurator.clearSystemProxy()
            completion(true, nil)
        } catch {
            completion(false, error.localizedDescription)
        }
    }

    func getSystemProxyState(completion: @escaping (Bool, Bool, String?) -> Void) {
        do {
            let enabled = try configurator.isSystemProxyEnabled()
            completion(true, enabled, nil)
        } catch {
            completion(false, false, error.localizedDescription)
        }
    }

    func getSystemProxyActiveTarget(completion: @escaping (Bool, String?, Int, String?) -> Void) {
        do {
            let target = try configurator.systemProxyActiveTarget()
            completion(true, target?.host, target?.port ?? 0, nil)
        } catch {
            completion(false, nil, 0, error.localizedDescription)
        }
    }

    func isSystemProxyConfigured(
        host: String,
        httpPort: Int,
        httpsPort: Int,
        socksPort: Int,
        completion: @escaping (Bool, Bool, String?) -> Void)
    {
        do {
            let configured = try configurator.isSystemProxyConfigured(
                host: host,
                httpPort: httpPort,
                httpsPort: httpsPort,
                socksPort: socksPort)
            completion(true, configured, nil)
        } catch {
            completion(false, false, error.localizedDescription)
        }
    }

    func getSystemProxyExceptions(completion: @escaping (Bool, String?, String?) -> Void) {
        do {
            let exceptions = try self.configurator.systemProxyExceptions()
            completion(true, exceptions.joined(separator: "\n"), nil)
        } catch {
            completion(false, nil, error.localizedDescription)
        }
    }

    func setSystemProxyExceptions(serializedExceptions: String, completion: @escaping (Bool, String?) -> Void) {
        do {
            let exceptions = serializedExceptions.components(separatedBy: .newlines)
            try self.configurator.setSystemProxyExceptions(exceptions)
            completion(true, nil)
        } catch {
            completion(false, error.localizedDescription)
        }
    }

    func terminateCoreProcesses(
        binaryPath: String,
        preferredPid: Int32,
        completion: @escaping (Bool, String?) -> Void)
    {
        do {
            try CoreProcessTerminator.terminate(binaryPath: binaryPath, preferredPid: preferredPid)
            completion(true, nil)
        } catch {
            completion(false, error.localizedDescription)
        }
    }
}

private final class ProxyHelperListenerDelegate: NSObject, NSXPCListenerDelegate {
    private let service = ProxyHelperService()

    func listener(_ listener: NSXPCListener, shouldAcceptNewConnection newConnection: NSXPCConnection) -> Bool {
        newConnection.exportedInterface = NSXPCInterface(with: ProxyHelperProtocol.self)
        newConnection.exportedObject = self.service
        newConnection.resume()
        return true
    }
}

@main
private struct ClashBarProxyHelperMain {
    static func main() {
        let delegate = ProxyHelperListenerDelegate()
        let listener = NSXPCListener(machServiceName: ProxyHelperConstants.machServiceName)
        listener.delegate = delegate
        listener.setConnectionCodeSigningRequirement(self.buildClientRequirement())
        listener.resume()
        dispatchMain()
    }

    private static func buildClientRequirement() -> String {
        let base = ProxyHelperConstants.allowedClientRequirement
        guard let teamID = selfTeamIdentifier(), !teamID.isEmpty else {
            return base
        }
        return "\(base) and certificate leaf[subject.OU] = \"\(teamID)\""
    }

    private static func selfTeamIdentifier() -> String? {
        var code: SecCode?
        guard SecCodeCopySelf(SecCSFlags(), &code) == errSecSuccess, let code else { return nil }
        var staticCode: SecStaticCode?
        guard SecCodeCopyStaticCode(code, SecCSFlags(), &staticCode) == errSecSuccess,
              let staticCode
        else { return nil }
        var info: CFDictionary?
        guard SecCodeCopySigningInformation(
            staticCode,
            SecCSFlags(rawValue: kSecCSSigningInformation),
            &info) == errSecSuccess,
            let dict = info as? [String: Any]
        else { return nil }
        return dict[kSecCodeInfoTeamIdentifier as String] as? String
    }
}
