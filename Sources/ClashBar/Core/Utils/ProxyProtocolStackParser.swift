import CryptoKit
import Foundation

struct ProxyProtocolStackLoadResult: Sendable {
    let stacks: [String: [String]]
    /// Node name -> `server` exactly as configured (domain or IP).
    let servers: [String: String]
    let fileSignatures: [String: String]
}

enum ProxyProtocolStackParser {
    private struct ProviderReference {
        let path: String?
        let url: String?
        let additionalPrefix: String
        let additionalSuffix: String
        let overrideDialerProxy: String?
    }

    private struct Collected {
        var stacks: [String: [String]] = [:]
        var servers: [String: String] = [:]
    }

    private struct ParsedShareURI {
        let name: String
        let layers: [String]
        let server: String?
    }

    private struct RawProxyEntry {
        var fields: [String: String] = [:]
        var nestedFields: [String: [String: String]] = [:]
    }

    static func currentFileSignatures(for paths: [String], fileManager: FileManager = .default) -> [String: String] {
        var signatures: [String: String] = [:]
        signatures.reserveCapacity(paths.count)
        for path in paths {
            signatures[path] = self.fileSignature(atPath: path, fileManager: fileManager) ?? "missing"
        }
        return signatures
    }

    static func loadStacks(
        configURL: URL,
        workingDirectoryURL: URL,
        fileManager: FileManager = .default) -> ProxyProtocolStackLoadResult
    {
        var collected = Collected()
        var trackedPaths: Set<String> = []
        var parsedProviderPaths: Set<String> = []

        let standardizedConfigPath = configURL.standardizedFileURL.path
        trackedPaths.insert(standardizedConfigPath)

        guard let configText = Self.readUTF8Text(at: configURL) else {
            return ProxyProtocolStackLoadResult(
                stacks: [:],
                servers: [:],
                fileSignatures: self.currentFileSignatures(for: Array(trackedPaths), fileManager: fileManager))
        }

        for entry in self.parseYAMLProxiesSection(from: configText, allowTopLevelSequence: false) {
            self.recordEntry(entry, into: &collected)
        }

        let configDirectoryURL = configURL.standardizedFileURL.deletingLastPathComponent()
        let providers = self.parseYAMLProxyProvidersSection(from: configText)
        for provider in providers {
            let candidates = self.candidateProviderFileURLs(
                provider: provider,
                workingDirectoryURL: workingDirectoryURL,
                configDirectoryURL: configDirectoryURL)
            for candidate in candidates {
                trackedPaths.insert(candidate.standardizedFileURL.path)
            }

            guard let providerURL = candidates.first(where: { fileManager.fileExists(atPath: $0.path) }) else {
                continue
            }

            let providerPath = providerURL.standardizedFileURL.path
            parsedProviderPaths.insert(providerPath)
            self.parseProviderFile(
                at: providerURL,
                prefix: provider.additionalPrefix,
                suffix: provider.additionalSuffix,
                overrideDialerProxy: provider.overrideDialerProxy,
                into: &collected)
        }

        // Fallback scan for cached provider files under standard Mihomo directories
        // (covers configs that define provider paths via complex YAML anchors/merges).
        let fallbackProviderDirs = [
            workingDirectoryURL.appendingPathComponent("proxies", isDirectory: true),
            workingDirectoryURL.appendingPathComponent("providers", isDirectory: true),
            workingDirectoryURL.appendingPathComponent("proxy_providers", isDirectory: true),
        ]
        for dirURL in fallbackProviderDirs {
            let dirPath = dirURL.standardizedFileURL.path
            trackedPaths.insert(dirPath)
            guard let files = self.scanRegularFiles(in: dirURL, fileManager: fileManager) else { continue }
            for fileURL in files {
                let filePath = fileURL.standardizedFileURL.path
                trackedPaths.insert(filePath)
                guard !parsedProviderPaths.contains(filePath) else { continue }
                self.parseProviderFile(at: fileURL, into: &collected)
            }
        }

        return ProxyProtocolStackLoadResult(
            stacks: collected.stacks,
            servers: collected.servers,
            fileSignatures: self.currentFileSignatures(for: Array(trackedPaths), fileManager: fileManager))
    }

    static func normalizedProtocolName(_ raw: String) -> String {
        let trimmed = raw.trimmed
        return switch trimmed.lowercased() {
        case "vless": "VLESS"
        case "vmess": "VMess"
        case "trojan": "Trojan"
        case "ss", "shadowsocks": "SS"
        case "ssr", "shadowsocksr": "SSR"
        case "hysteria2", "hy2": "Hysteria2"
        case "hysteria": "Hysteria"
        case "tuic": "TUIC"
        case "anytls": "AnyTLS"
        case "wireguard": "WireGuard"
        case "snell": "Snell"
        case "mieru": "Mieru"
        case "socks5": "SOCKS5"
        case "http": "HTTP"
        case "ssh": "SSH"
        case "sudoku": "Sudoku"
        case "masque": "MASQUE"
        default: trimmed
        }
    }

    static func buildLayers(from rawType: String, extraDialerProxy: String? = nil) -> [String] {
        let normalized = self.normalizedProtocolName(rawType)
        guard !normalized.isEmpty else { return [] }
        var layers = [normalized]
        if let dialer = extraDialerProxy?.trimmedNonEmpty {
            self.appendUniqueLayer("via \(dialer)", to: &layers)
        }
        return layers
    }

    private static func parseProviderFile(
        at url: URL,
        prefix: String = "",
        suffix: String = "",
        overrideDialerProxy: String? = nil,
        into collected: inout Collected)
    {
        guard let providerText = readUTF8Text(at: url) else { return }
        let yamlEntries = self.parseYAMLProxiesSection(from: providerText, allowTopLevelSequence: true)
        if !yamlEntries.isEmpty {
            for entry in yamlEntries {
                self.recordEntry(
                    entry,
                    prefix: prefix,
                    suffix: suffix,
                    overrideDialerProxy: overrideDialerProxy,
                    into: &collected)
            }
            return
        }

        for parsed in self.parseShareURIList(from: providerText) {
            var effectiveLayers = parsed.layers
            if let overrideDialer = overrideDialerProxy?.trimmedNonEmpty {
                self.appendUniqueLayer("via \(overrideDialer)", to: &effectiveLayers)
            }
            self.store(
                layers: effectiveLayers,
                server: parsed.server,
                names: self.nodeNames(rawName: parsed.name, prefix: prefix, suffix: suffix),
                into: &collected)
        }
    }

    private static func recordEntry(
        _ entry: RawProxyEntry,
        prefix: String = "",
        suffix: String = "",
        overrideDialerProxy: String? = nil,
        into collected: inout Collected)
    {
        guard let rawName = entry.fields["name"]?.trimmedNonEmpty else { return }
        let layers = self.extractProtocolLayers(from: entry, overrideDialerProxy: overrideDialerProxy)
        guard !layers.isEmpty else { return }
        self.store(
            layers: layers,
            server: entry.fields["server"],
            names: self.nodeNames(rawName: rawName, prefix: prefix, suffix: suffix),
            into: &collected)
    }

    /// A provider's prefix/suffix decorate node names; the raw name is kept as a fallback key.
    private static func nodeNames(rawName: String, prefix: String, suffix: String) -> [String] {
        guard !prefix.isEmpty || !suffix.isEmpty else { return [rawName] }
        return ["\(prefix)\(rawName)\(suffix)", rawName]
    }

    private static func store(
        layers: [String],
        server: String?,
        names: [String],
        into collected: inout Collected)
    {
        guard !layers.isEmpty else { return }
        let server = server?.trimmedNonEmpty
        for name in names where collected.stacks[name] == nil {
            collected.stacks[name] = layers
            if let server {
                collected.servers[name] = server
            }
        }
    }

    private static func extractProtocolLayers(
        from entry: RawProxyEntry,
        overrideDialerProxy: String?) -> [String]
    {
        guard let rawType = entry.fields["type"]?.trimmedNonEmpty else { return [] }
        let lowerType = rawType.lowercased()
        var layers = [self.normalizedProtocolName(rawType)]

        // 1. Transport layer (network / default transport / plugin / obfs / cipher)
        if let transport = self.resolveTransportLayer(entry: entry, lowerType: lowerType) {
            self.appendUniqueLayer(transport, to: &layers)
        }

        if lowerType == "ss" || lowerType == "shadowsocks",
           let cipher = entry.fields["cipher"]?.trimmedNonEmpty,
           cipher.caseInsensitiveCompare("none") != .orderedSame
        {
            self.appendUniqueLayer(cipher, to: &layers)
        }

        for pluginLayer in self.resolvePluginAndObfsLayers(entry: entry) {
            self.appendUniqueLayer(pluginLayer, to: &layers)
        }

        // 2. Security layer (Reality / TLS / Vision / ECH)
        let hasReality = self.hasRealityConfig(entry: entry)
        let hasTLS = self.parseBool(entry.fields["tls"]) == true
            || self.parseBool(entry.nestedFields["plugin-opts"]?["tls"]) == true
        if hasReality {
            self.appendUniqueLayer("Reality", to: &layers)
        } else if hasTLS || lowerType == "trojan" || lowerType == "anytls" {
            self.appendUniqueLayer("TLS", to: &layers)
        }

        if let flow = entry.fields["flow"]?.trimmedNonEmpty,
           flow.caseInsensitiveCompare("none") != .orderedSame
        {
            let lowerFlow = flow.lowercased()
            if lowerFlow.contains("vision") {
                self.appendUniqueLayer("Vision", to: &layers)
            } else if lowerFlow.contains("xtls") {
                self.appendUniqueLayer("XTLS", to: &layers)
            } else {
                self.appendUniqueLayer(flow, to: &layers)
            }
        }

        if self.parseBool(entry.nestedFields["ech-opts"]?["enable"]) == true {
            self.appendUniqueLayer("ECH", to: &layers)
        }

        // 3. Multiplexing & dialer-proxy chaining
        if let smux = entry.nestedFields["smux"], self.parseBool(smux["enabled"]) == true {
            if let proto = smux["protocol"]?.trimmedNonEmpty {
                self.appendUniqueLayer(proto, to: &layers)
            } else {
                self.appendUniqueLayer("Mux", to: &layers)
            }
        }

        let dialerProxy = entry.fields["dialer-proxy"]?.trimmedNonEmpty ?? overrideDialerProxy?.trimmedNonEmpty
        if let dialerProxy {
            self.appendUniqueLayer("via \(dialerProxy)", to: &layers)
        }

        return layers
    }

    private static func resolveTransportLayer(entry: RawProxyEntry, lowerType: String) -> String? {
        if let rawNetwork = entry.fields["network"]?.trimmedNonEmpty, let explicit = self.normalizedTransportName(
            rawNetwork,
            includeTCP: true)
        {
            return explicit
        }
        if entry.nestedFields["ws-opts"] != nil {
            return "WS"
        }
        if entry.nestedFields["grpc-opts"] != nil {
            return "gRPC"
        }
        if entry.nestedFields["h2-opts"] != nil {
            return "H2"
        }
        if entry.nestedFields["http-opts"] != nil {
            return "HTTP"
        }
        if entry.nestedFields["xhttp-opts"] != nil || entry.nestedFields["splithttp-opts"] != nil {
            return "XHTTP"
        }

        switch lowerType {
        case "vless", "vmess", "trojan":
            return "TCP"
        case "hysteria2", "hy2", "hysteria", "tuic":
            return "QUIC"
        case "wireguard":
            return "UDP"
        default:
            return nil
        }
    }

    private static func normalizedTransportName(_ raw: String, includeTCP: Bool) -> String? {
        switch raw.trimmed.lowercased() {
        case "": nil
        case "tcp", "raw": includeTCP ? "TCP" : nil
        case "ws", "websocket": "WS"
        case "grpc": "gRPC"
        case "h2", "http2": "H2"
        case "http": "HTTP"
        case "httpupgrade": "HTTPUpgrade"
        case "xhttp", "splithttp": "XHTTP"
        case "kcp", "mkcp": "mKCP"
        case "quic": "QUIC"
        default: raw.trimmed.uppercased()
        }
    }

    private static func resolvePluginAndObfsLayers(entry: RawProxyEntry) -> [String] {
        var result: [String] = []
        let pluginOpts = entry.nestedFields["plugin-opts"] ?? [:]

        if let plugin = entry.fields["plugin"]?.trimmedNonEmpty {
            switch plugin.lowercased() {
            case "obfs", "obfs-local", "simple-obfs":
                if let mode = pluginOpts["mode"]?.trimmedNonEmpty {
                    result.append("obfs-\(mode.lowercased())")
                } else {
                    result.append("obfs")
                }
            case "v2ray-plugin":
                let mode = pluginOpts["mode"]?.trimmedNonEmpty?.lowercased()
                result.append(mode == "websocket" ? "v2ray-ws" : "v2ray-plugin")
            case "shadow-tls":
                if let version = pluginOpts["version"]?.trimmedNonEmpty {
                    result.append("ShadowTLS v\(version)")
                } else {
                    result.append("ShadowTLS")
                }
            case "restls":
                result.append("Restls")
            case "gost-plugin":
                result.append("gost")
            default:
                result.append(plugin)
            }
        }

        if let obfs = entry.fields["obfs"]?.trimmedNonEmpty {
            let lowerObfs = obfs.lowercased()
            if lowerObfs != "plain", lowerObfs != "none" {
                result.append(lowerObfs == "salamander" ? "Salamander" : obfs)
            }
        } else if let obfsMode = entry.nestedFields["obfs-opts"]?["mode"]?.trimmedNonEmpty {
            result.append("obfs-\(obfsMode.lowercased())")
        }

        return result
    }

    private static func hasRealityConfig(entry: RawProxyEntry) -> Bool {
        guard let realityOpts = entry.nestedFields["reality-opts"] else { return false }
        if let publicKey = realityOpts["public-key"]?.trimmedNonEmpty, !publicKey.isEmpty {
            return true
        }
        return !realityOpts.isEmpty
    }

    private static func appendUniqueLayer(_ layer: String, to layers: inout [String]) {
        guard let cleaned = layer.trimmedNonEmpty,
              !layers.contains(where: { $0.caseInsensitiveCompare(cleaned) == .orderedSame }) else { return }
        layers.append(cleaned)
    }

    private static func parseBool(_ value: String?) -> Bool? {
        guard let value = value?.trimmed.lowercased() else { return nil }
        switch value {
        case "true", "yes", "on", "1": return true
        case "false", "no", "off", "0": return false
        default: return nil
        }
    }

    // MARK: - Provider File Resolution

    private static func candidateProviderFileURLs(
        provider: ProviderReference,
        workingDirectoryURL: URL,
        configDirectoryURL: URL) -> [URL]
    {
        var candidates: [URL] = []

        if let rawPath = provider.path?.trimmedNonEmpty {
            if rawPath.hasPrefix("/") {
                candidates.append(URL(fileURLWithPath: rawPath))
            } else {
                candidates.append(workingDirectoryURL.appendingPathComponent(rawPath))
                candidates.append(configDirectoryURL.appendingPathComponent(rawPath))
            }
        }

        if let urlString = provider.url?.trimmedNonEmpty {
            let digest = Insecure.MD5.hash(data: Data(urlString.utf8))
            let md5Hex = digest.map { String(format: "%02x", $0) }.joined()
            candidates.append(
                workingDirectoryURL
                    .appendingPathComponent("proxies", isDirectory: true)
                    .appendingPathComponent(md5Hex, isDirectory: false))
        }

        var seen: Set<String> = []
        return candidates.filter { seen.insert($0.standardizedFileURL.path).inserted }
    }

    private static func scanRegularFiles(in directoryURL: URL, fileManager: FileManager) -> [URL]? {
        guard fileManager.fileExists(atPath: directoryURL.path) else { return nil }
        let keys: Set<URLResourceKey> = [.isRegularFileKey]
        guard let children = try? fileManager.contentsOfDirectory(
            at: directoryURL,
            includingPropertiesForKeys: Array(keys),
            options: [.skipsHiddenFiles])
        else {
            return nil
        }

        return children.filter { url in
            (try? url.resolvingSymlinksInPath().resourceValues(forKeys: keys).isRegularFile) == true
        }
    }

    private static func fileSignature(atPath path: String, fileManager: FileManager) -> String? {
        // Follow symlinks: `attributesOfItem` describes the link itself, so edits to a symlinked
        // config or provider file would otherwise never change its signature.
        let resolvedPath = URL(fileURLWithPath: path).resolvingSymlinksInPath().path
        guard let attrs = try? fileManager.attributesOfItem(atPath: resolvedPath) else { return nil }
        let size = (attrs[.size] as? NSNumber)?.int64Value ?? 0
        let mtime = (attrs[.modificationDate] as? Date)?.timeIntervalSince1970 ?? 0
        // The resolved path is part of the signature so re-pointing a link to another file with
        // the same size and mtime still counts as a change.
        return "\(resolvedPath):\(size):\(Int64((mtime * 1000).rounded()))"
    }

    private static func readUTF8Text(at url: URL) -> String? {
        guard let data = try? Data(contentsOf: url), !data.isEmpty,
              var text = String(data: data, encoding: .utf8) else { return nil }
        if text.hasPrefix("\u{FEFF}") {
            text.removeFirst()
        }
        return text
    }

    // MARK: - Lightweight YAML Section Parsing

    private static func parseYAMLProxiesSection(from text: String, allowTopLevelSequence: Bool) -> [RawProxyEntry] {
        let lines = text.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline).map(String.init)
        let startIndex: Int
        if let sectionStart = self.findTopLevelSectionStart(named: "proxies", in: lines) {
            startIndex = sectionStart + 1
        } else if allowTopLevelSequence, self.startsWithYAMLSequence(lines) {
            startIndex = 0
        } else {
            return []
        }

        var entries: [RawProxyEntry] = []
        var currentEntry: RawProxyEntry?
        var listItemIndent: Int?
        var itemKeyIndent: Int?
        var currentSubBlockKey: String?
        var currentSubBlockIndent: Int?
        var pendingFlowBuffer: String?

        func flushCurrentEntry() {
            if let entry = currentEntry {
                entries.append(entry)
                currentEntry = nil
            }
            itemKeyIndent = nil
            currentSubBlockKey = nil
            currentSubBlockIndent = nil
        }

        var index = startIndex
        while index < lines.count {
            let line = lines[index]
            index += 1

            let stripped = self.stripYAMLComment(from: line)
            let trimmed = stripped.trimmed
            if trimmed.isEmpty {
                continue
            }

            let indent = self.leadingSpaceCount(in: line)
            let isListMarker = trimmed == "-" || trimmed.hasPrefix("- ")

            // In YAML, sequence items under `proxies:` may be at indent 0 (e.g. `proxies:\n- name: ...`).
            // Only terminate the section when another top-level non-list key begins at indent 0.
            if indent == 0, pendingFlowBuffer == nil, !isListMarker {
                break
            }

            if var buffer = pendingFlowBuffer {
                buffer.append(" ")
                buffer.append(trimmed)
                if self.isFlowMappingBalanced(buffer) {
                    if let parsed = self.parseFlowMappingEntry(buffer) {
                        entries.append(parsed)
                    }
                    pendingFlowBuffer = nil
                } else {
                    pendingFlowBuffer = buffer
                }
                continue
            }

            if isListMarker, listItemIndent == nil || indent <= (listItemIndent ?? indent) {
                flushCurrentEntry()
                listItemIndent = indent

                let afterDash = trimmed.count > 1 ? String(trimmed.dropFirst(1)).trimmed : ""
                if afterDash.hasPrefix("{") {
                    if self.isFlowMappingBalanced(afterDash) {
                        if let parsed = self.parseFlowMappingEntry(afterDash) {
                            entries.append(parsed)
                        }
                    } else {
                        pendingFlowBuffer = afterDash
                    }
                } else {
                    var entry = RawProxyEntry()
                    if let (key, value) = self.splitKeyValue(afterDash, allowCompactColon: false) {
                        let keyIndent = indent + 2
                        self.applyKeyValue(
                            key: key,
                            value: value,
                            indent: keyIndent,
                            entry: &entry,
                            subBlockKey: &currentSubBlockKey,
                            subBlockIndent: &currentSubBlockIndent)
                        itemKeyIndent = keyIndent
                    }
                    currentEntry = entry
                }
                continue
            }

            guard var entry = currentEntry else { continue }

            if itemKeyIndent == nil {
                itemKeyIndent = indent
            }

            if let subKey = currentSubBlockKey, let subIndent = currentSubBlockIndent, indent > subIndent {
                if let (key, value) = self.splitKeyValue(trimmed, allowCompactColon: false) {
                    let normalizedKey = key.lowercased()
                    if !value.isEmpty {
                        entry.nestedFields[subKey, default: [:]][normalizedKey] = self.unquoteYAMLScalar(value)
                    }
                }
                currentEntry = entry
                continue
            } else {
                currentSubBlockKey = nil
                currentSubBlockIndent = nil
            }

            if let expectedIndent = itemKeyIndent, indent <= expectedIndent + 1,
               let (key, value) = self.splitKeyValue(trimmed, allowCompactColon: false)
            {
                self.applyKeyValue(
                    key: key,
                    value: value,
                    indent: indent,
                    entry: &entry,
                    subBlockKey: &currentSubBlockKey,
                    subBlockIndent: &currentSubBlockIndent)
                currentEntry = entry
            }
        }

        flushCurrentEntry()
        return entries
    }

    private static func startsWithYAMLSequence(_ lines: [String]) -> Bool {
        for line in lines {
            let trimmed = self.stripYAMLComment(from: line).trimmed
            if trimmed.isEmpty || trimmed == "---" {
                continue
            }
            return trimmed == "-" || trimmed.hasPrefix("- ")
        }
        return false
    }

    private static func parseYAMLProxyProvidersSection(from text: String) -> [ProviderReference] {
        let lines = text.split(omittingEmptySubsequences: false, whereSeparator: \.isNewline).map(String.init)
        guard let sectionStart = self.findTopLevelSectionStart(named: "proxy-providers", in: lines) else {
            return []
        }

        var providers: [ProviderReference] = []
        var providerIndent: Int?
        var inOverride = false
        var overrideIndent: Int?

        var currentPath: String?
        var currentURL: String?
        var currentPrefix = ""
        var currentSuffix = ""
        var currentOverrideDialer: String?
        var hasActiveProvider = false

        func flushProvider() {
            guard hasActiveProvider else { return }
            providers.append(ProviderReference(
                path: currentPath,
                url: currentURL,
                additionalPrefix: currentPrefix,
                additionalSuffix: currentSuffix,
                overrideDialerProxy: currentOverrideDialer))
            currentPath = nil
            currentURL = nil
            currentPrefix = ""
            currentSuffix = ""
            currentOverrideDialer = nil
            hasActiveProvider = false
            inOverride = false
            overrideIndent = nil
        }

        for index in (sectionStart + 1)..<lines.count {
            let line = lines[index]
            let stripped = self.stripYAMLComment(from: line)
            let trimmed = stripped.trimmed
            if trimmed.isEmpty {
                continue
            }

            let indent = self.leadingSpaceCount(in: line)
            if indent == 0 {
                break
            }

            if providerIndent == nil {
                providerIndent = indent
            }

            if indent == providerIndent {
                flushProvider()
                if let (_, value) = self.splitKeyValue(trimmed, allowCompactColon: false) {
                    hasActiveProvider = true
                    let cleaned = self.stripLeadingYAMLAnchor(from: value)
                    if cleaned.hasPrefix("{"), let map = self.parseFlowMapFlat(cleaned) {
                        currentPath = map["path"]
                        currentURL = map["url"]
                    }
                }
                continue
            }

            guard hasActiveProvider else { continue }

            if inOverride, let oIndent = overrideIndent, indent > oIndent {
                if let (key, value) = self.splitKeyValue(trimmed, allowCompactColon: false) {
                    let scalar = self.unquoteYAMLScalar(value)
                    switch key.lowercased() {
                    case "additional-prefix": currentPrefix = scalar
                    case "additional-suffix": currentSuffix = scalar
                    case "dialer-proxy": currentOverrideDialer = scalar
                    default: break
                    }
                }
                continue
            } else {
                inOverride = false
                overrideIndent = nil
            }

            if let (key, value) = self.splitKeyValue(trimmed, allowCompactColon: false) {
                let cleaned = self.stripLeadingYAMLAnchor(from: value)
                switch key.lowercased() {
                case "path":
                    currentPath = self.unquoteYAMLScalar(cleaned)
                case "url":
                    currentURL = self.unquoteYAMLScalar(cleaned)
                case "override":
                    if cleaned.hasPrefix("{"), let map = self.parseFlowMapFlat(cleaned) {
                        currentPrefix = map["additional-prefix"] ?? currentPrefix
                        currentSuffix = map["additional-suffix"] ?? currentSuffix
                        currentOverrideDialer = map["dialer-proxy"] ?? currentOverrideDialer
                    } else if cleaned.isEmpty {
                        inOverride = true
                        overrideIndent = indent
                    }
                default:
                    break
                }
            }
        }

        flushProvider()
        return providers
    }

    private static func findTopLevelSectionStart(named key: String, in lines: [String]) -> Int? {
        for (index, line) in lines.enumerated() {
            guard self.leadingSpaceCount(in: line) == 0 else { continue }
            let stripped = self.stripYAMLComment(from: line).trimmed
            guard let (parsedKey, _) = self.splitKeyValue(stripped, allowCompactColon: false) else { continue }
            if parsedKey == key {
                return index
            }
        }
        return nil
    }

    private static func applyKeyValue(
        key: String,
        value: String,
        indent: Int,
        entry: inout RawProxyEntry,
        subBlockKey: inout String?,
        subBlockIndent: inout Int?)
    {
        let normalizedKey = key.lowercased()
        let cleanedValue = self.stripLeadingYAMLAnchor(from: value)
        if cleanedValue.isEmpty {
            if Self.interestingNestedKeys.contains(normalizedKey) {
                subBlockKey = normalizedKey
                subBlockIndent = indent
                if entry.nestedFields[normalizedKey] == nil {
                    entry.nestedFields[normalizedKey] = [:]
                }
            }
            return
        }

        if cleanedValue.hasPrefix("{") {
            if Self.interestingNestedKeys.contains(normalizedKey),
               let nested = self.parseFlowMapFlat(cleanedValue)
            {
                entry.nestedFields[normalizedKey] = nested
            }
            return
        }

        if Self.interestingScalarKeys.contains(normalizedKey) {
            entry.fields[normalizedKey] = self.unquoteYAMLScalar(cleanedValue)
        }
    }

    private static let interestingScalarKeys: Set<String> = [
        "name",
        "type",
        "network",
        "tls",
        "flow",
        "cipher",
        "plugin",
        "obfs",
        "dialer-proxy",
        "server",
    ]

    private static let interestingNestedKeys: Set<String> = [
        "reality-opts",
        "ws-opts",
        "grpc-opts",
        "h2-opts",
        "http-opts",
        "xhttp-opts",
        "splithttp-opts",
        "plugin-opts",
        "obfs-opts",
        "smux",
        "ech-opts",
    ]

    // MARK: - Flow Mapping Parser

    private static func parseFlowMappingEntry(_ raw: String) -> RawProxyEntry? {
        guard let pairs = self.splitFlowMappingPairs(raw) else { return nil }
        var entry = RawProxyEntry()
        for (key, value) in pairs {
            let normalizedKey = key.lowercased()
            let cleanedValue = self.stripLeadingYAMLAnchor(from: value)
            if cleanedValue.hasPrefix("{") {
                if Self.interestingNestedKeys.contains(normalizedKey),
                   let nested = self.parseFlowMapFlat(cleanedValue)
                {
                    entry.nestedFields[normalizedKey] = nested
                }
            } else if Self.interestingScalarKeys.contains(normalizedKey) {
                entry.fields[normalizedKey] = self.unquoteYAMLScalar(cleanedValue)
            }
        }
        return entry.fields["name"] != nil ? entry : nil
    }

    private static func parseFlowMapFlat(_ raw: String) -> [String: String]? {
        guard let pairs = self.splitFlowMappingPairs(raw) else { return nil }
        var map: [String: String] = [:]
        for (key, value) in pairs {
            map[key.lowercased()] = self.unquoteYAMLScalar(value)
        }
        return map
    }

    private static func splitFlowMappingPairs(_ raw: String) -> [(String, String)]? {
        let trimmed = raw.trimmed
        guard trimmed.hasPrefix("{"), trimmed.hasSuffix("}") else { return nil }
        let inner = String(trimmed.dropFirst().dropLast())

        var pairs: [(String, String)] = []
        var tokenStart = inner.startIndex
        var depthBrace = 0
        var depthBracket = 0
        var inSingleQuote = false
        var inDoubleQuote = false
        var escaped = false

        var index = inner.startIndex
        while index < inner.endIndex {
            let ch = inner[index]
            if inDoubleQuote {
                if escaped {
                    escaped = false
                } else if ch == "\\" {
                    escaped = true
                } else if ch == "\"" {
                    inDoubleQuote = false
                }
            } else if inSingleQuote {
                if ch == "'" {
                    let next = inner.index(after: index)
                    if next < inner.endIndex, inner[next] == "'" {
                        index = next
                    } else {
                        inSingleQuote = false
                    }
                }
            } else {
                switch ch {
                case "\"": inDoubleQuote = true
                case "'": inSingleQuote = true
                case "{": depthBrace += 1
                case "}": depthBrace = max(0, depthBrace - 1)
                case "[": depthBracket += 1
                case "]": depthBracket = max(0, depthBracket - 1)
                case "," where depthBrace == 0 && depthBracket == 0:
                    let segment = String(inner[tokenStart..<index])
                    if let pair = self.splitKeyValue(segment, allowCompactColon: true) {
                        pairs.append(pair)
                    }
                    tokenStart = inner.index(after: index)
                default: break
                }
            }
            index = inner.index(after: index)
        }

        let tail = String(inner[tokenStart..<inner.endIndex])
        if let pair = self.splitKeyValue(tail, allowCompactColon: true) {
            pairs.append(pair)
        }
        return pairs
    }

    private static func isFlowMappingBalanced(_ raw: String) -> Bool {
        var depth = 0
        var inSingleQuote = false
        var inDoubleQuote = false
        var escaped = false
        var sawOpening = false

        var index = raw.startIndex
        while index < raw.endIndex {
            let ch = raw[index]
            if inDoubleQuote {
                if escaped {
                    escaped = false
                } else if ch == "\\" {
                    escaped = true
                } else if ch == "\"" {
                    inDoubleQuote = false
                }
            } else if inSingleQuote {
                if ch == "'" {
                    let next = raw.index(after: index)
                    if next < raw.endIndex, raw[next] == "'" {
                        index = next
                    } else {
                        inSingleQuote = false
                    }
                }
            } else {
                if ch == "\"" {
                    inDoubleQuote = true
                } else if ch == "'" {
                    inSingleQuote = true
                } else if ch == "{" {
                    sawOpening = true; depth += 1
                } else if ch == "}" {
                    depth -= 1
                }
            }
            index = raw.index(after: index)
        }
        return sawOpening && depth <= 0 && !inSingleQuote && !inDoubleQuote
    }

    // MARK: - Scalar & Line Helpers

    private static func leadingSpaceCount(in line: String) -> Int {
        var count = 0
        for ch in line {
            if ch == " " {
                count += 1
            } else if ch == "\t" {
                count += 2
            } else {
                break
            }
        }
        return count
    }

    private static func stripYAMLComment(from line: String) -> String {
        var inSingleQuote = false
        var inDoubleQuote = false
        var escaped = false
        var previousWasWhitespace = true

        var index = line.startIndex
        while index < line.endIndex {
            let ch = line[index]
            if inDoubleQuote {
                if escaped {
                    escaped = false
                } else if ch == "\\" {
                    escaped = true
                } else if ch == "\"" {
                    inDoubleQuote = false
                }
            } else if inSingleQuote {
                if ch == "'" {
                    let next = line.index(after: index)
                    if next < line.endIndex, line[next] == "'" {
                        index = next
                    } else {
                        inSingleQuote = false
                    }
                }
            } else {
                if ch == "\"" {
                    inDoubleQuote = true
                } else if ch == "'" {
                    inSingleQuote = true
                } else if ch == "#", previousWasWhitespace {
                    return String(line[..<index])
                }
            }
            previousWasWhitespace = ch.isWhitespace
            index = line.index(after: index)
        }
        return line
    }

    private static func splitKeyValue(_ text: String, allowCompactColon: Bool) -> (String, String)? {
        let trimmed = text.trimmed
        guard !trimmed.isEmpty else { return nil }

        var inSingleQuote = false
        var inDoubleQuote = false
        var escaped = false
        var index = trimmed.startIndex

        while index < trimmed.endIndex {
            let ch = trimmed[index]
            if inDoubleQuote {
                if escaped {
                    escaped = false
                } else if ch == "\\" {
                    escaped = true
                } else if ch == "\"" {
                    inDoubleQuote = false
                }
            } else if inSingleQuote {
                if ch == "'" {
                    let next = trimmed.index(after: index)
                    if next < trimmed.endIndex, trimmed[next] == "'" {
                        index = next
                    } else {
                        inSingleQuote = false
                    }
                }
            } else if ch == "\"" {
                inDoubleQuote = true
            } else if ch == "'" {
                inSingleQuote = true
            } else if ch == ":" {
                let next = trimmed.index(after: index)
                let isSeparator = allowCompactColon || next == trimmed.endIndex || trimmed[next].isWhitespace
                if isSeparator {
                    let rawKey = String(trimmed[..<index]).trimmed
                    let key = self.unquoteYAMLScalar(rawKey)
                    let value = next == trimmed.endIndex ? "" : String(trimmed[next...]).trimmed
                    return key.isEmpty ? nil : (key, value)
                }
            }
            index = trimmed.index(after: index)
        }
        return nil
    }

    private static func stripLeadingYAMLAnchor(from value: String) -> String {
        let trimmed = value.trimmed
        guard trimmed.hasPrefix("&") else { return trimmed }
        guard let space = trimmed.firstIndex(where: \.isWhitespace) else { return "" }
        return String(trimmed[space...]).trimmed
    }

    private static func unquoteYAMLScalar(_ raw: String) -> String {
        let trimmed = raw.trimmed
        guard trimmed.count >= 2 else { return trimmed }

        if trimmed.hasPrefix("'"), trimmed.hasSuffix("'") {
            return String(trimmed.dropFirst().dropLast()).replacingOccurrences(of: "''", with: "'")
        }

        if trimmed.hasPrefix("\""), trimmed.hasSuffix("\"") {
            return self.unescapeYAMLDoubleQuoted(String(trimmed.dropFirst().dropLast()))
        }

        return trimmed
    }

    private static func unescapeYAMLDoubleQuoted(_ text: String) -> String {
        guard text.contains("\\") else { return text }
        var output = ""
        output.reserveCapacity(text.count)

        var index = text.startIndex
        while index < text.endIndex {
            let ch = text[index]
            guard ch == "\\" else {
                output.append(ch)
                index = text.index(after: index)
                continue
            }

            let next = text.index(after: index)
            guard next < text.endIndex else {
                output.append("\\")
                break
            }

            let esc = text[next]
            switch esc {
            case "\"": output.append("\""); index = text.index(after: next)
            case "\\": output.append("\\"); index = text.index(after: next)
            case "/": output.append("/"); index = text.index(after: next)
            case "n": output.append("\n"); index = text.index(after: next)
            case "r": output.append("\r"); index = text.index(after: next)
            case "t": output.append("\t"); index = text.index(after: next)
            case "u", "U":
                let hexLen = esc == "u" ? 4 : 8
                let hexStart = text.index(after: next)
                if let hexEnd = text.index(hexStart, offsetBy: hexLen, limitedBy: text.endIndex),
                   let codePoint = UInt32(text[hexStart..<hexEnd], radix: 16),
                   let scalar = UnicodeScalar(codePoint)
                {
                    output.unicodeScalars.append(scalar)
                    index = hexEnd
                } else {
                    output.append("\\")
                    output.append(esc)
                    index = text.index(after: next)
                }
            default:
                output.append(esc)
                index = text.index(after: next)
            }
        }
        return output
    }

    // MARK: - Share URI List Fallback (Plain or Base64)

    private static func parseShareURIList(from text: String) -> [ParsedShareURI] {
        let decodedText: String
        let trimmed = text.trimmed
        if trimmed.contains("://") {
            decodedText = trimmed
        } else if let decoded = self.decodeBase64UTF8(trimmed), decoded.contains("://") {
            decodedText = decoded
        } else {
            return []
        }

        var results: [ParsedShareURI] = []
        for rawLine in decodedText.split(whereSeparator: \.isNewline) {
            let line = String(rawLine).trimmed
            guard !line.isEmpty else { continue }
            if let parsed = self.parseSingleShareURI(line) {
                results.append(parsed)
            }
        }
        return results
    }

    private static func parseSingleShareURI(_ line: String) -> ParsedShareURI? {
        let lower = line.lowercased()
        if lower.hasPrefix("vmess://") {
            let payload = String(line.dropFirst("vmess://".count))
            guard let jsonText = self.decodeBase64UTF8(payload),
                  let data = jsonText.data(using: .utf8),
                  let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let name = (obj["ps"] as? String)?.trimmedNonEmpty
            else { return nil }

            var layers = ["VMess"]
            if let net = obj["net"] as? String,
               let transport = self.normalizedTransportName(net, includeTCP: true)
            {
                self.appendUniqueLayer(transport, to: &layers)
            } else {
                self.appendUniqueLayer("TCP", to: &layers)
            }
            if let tls = (obj["tls"] as? String)?.trimmed.lowercased(), !tls.isEmpty, tls != "none" {
                self.appendUniqueLayer(tls == "reality" ? "Reality" : "TLS", to: &layers)
            }
            let server = (obj["add"] as? String)?.trimmedNonEmpty
            return ParsedShareURI(name: name, layers: layers, server: server)
        }

        guard let components = URLComponents(string: line),
              let scheme = components.scheme?.lowercased(),
              let rawFragment = components.fragment?.trimmedNonEmpty
        else { return nil }

        let name = rawFragment.removingPercentEncoding ?? rawFragment
        let server = components.host?.trimmedNonEmpty
        func parsed(_ layers: [String]) -> ParsedShareURI {
            ParsedShareURI(name: name, layers: layers, server: server)
        }
        let query = Dictionary(
            (components.queryItems ?? []).compactMap { item -> (String, String)? in
                guard let value = item.value?.trimmedNonEmpty else { return nil }
                return (item.name.lowercased(), value)
            },
            uniquingKeysWith: { first, _ in first })

        switch scheme {
        case "vless", "trojan":
            var layers = [self.normalizedProtocolName(scheme)]
            if let net = query["type"], let transport = self.normalizedTransportName(net, includeTCP: true) {
                self.appendUniqueLayer(transport, to: &layers)
            } else {
                self.appendUniqueLayer("TCP", to: &layers)
            }
            let security = query["security"]?.lowercased()
            if security == "reality" || query["pbk"] != nil {
                self.appendUniqueLayer("Reality", to: &layers)
            } else if security == "tls" || scheme == "trojan" {
                self.appendUniqueLayer("TLS", to: &layers)
            }
            if let flow = query["flow"]?.lowercased(), flow.contains("vision") {
                self.appendUniqueLayer("Vision", to: &layers)
            }
            return parsed(layers)

        case "hysteria2", "hy2":
            var layers = ["Hysteria2", "QUIC"]
            if let obfs = query["obfs"], obfs.lowercased() != "none" {
                self.appendUniqueLayer(obfs.lowercased() == "salamander" ? "Salamander" : obfs, to: &layers)
            }
            return parsed(layers)

        case "tuic":
            return parsed(["TUIC", "QUIC"])

        case "anytls":
            return parsed(["AnyTLS", "TLS"])

        case "ss":
            var layers = ["SS"]
            if let plugin = query["plugin"]?.lowercased() {
                if plugin.contains("obfs=tls") {
                    self.appendUniqueLayer("obfs-tls", to: &layers)
                } else if plugin.contains("obfs=http") {
                    self.appendUniqueLayer("obfs-http", to: &layers)
                } else if plugin.contains("v2ray-plugin") {
                    self.appendUniqueLayer("v2ray-plugin", to: &layers)
                    if plugin.contains("tls") {
                        self.appendUniqueLayer("TLS", to: &layers)
                    }
                } else if plugin.contains("shadow-tls") {
                    self.appendUniqueLayer("ShadowTLS", to: &layers)
                }
            }
            return parsed(layers)

        default:
            return nil
        }
    }

    private static func decodeBase64UTF8(_ raw: String) -> String? {
        var cleaned = raw
            .replacingOccurrences(of: "-", with: "+")
            .replacingOccurrences(of: "_", with: "/")
            .filter { !$0.isWhitespace }
        let remainder = cleaned.count % 4
        if remainder != 0 {
            cleaned.append(String(repeating: "=", count: 4 - remainder))
        }
        guard let data = Data(base64Encoded: cleaned) else { return nil }
        return String(data: data, encoding: .utf8)
    }
}
