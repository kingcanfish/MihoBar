import Combine
import Foundation

@MainActor
final class ProxyStore: ObservableObject {
    var proxyGroups: [ProxyGroup] = [] {
        willSet { self.publishChangeIfNeeded(current: self.proxyGroups, next: newValue) }
        didSet {
            guard oldValue != self.proxyGroups else { return }
            self.nodesInGroupLatencyTestCache = nil
            self.proxyGroupsByName = Dictionary(
                self.proxyGroups.map { ($0.name, $0) },
                uniquingKeysWith: { first, _ in first })
        }
    }

    /// Name index for `proxyGroups`; row rendering resolves selection chains per node.
    private(set) var proxyGroupsByName: [String: ProxyGroup] = [:]

    /// Bumped whenever node type / dialer / protocol-stack metadata changes, so derived layout
    /// (e.g. the node popover width) can be cached against it.
    private(set) var nodeMetadataRevision = 0

    var groupLatencyLoading: Set<String> = [] {
        willSet { self.publishChangeIfNeeded(current: self.groupLatencyLoading, next: newValue) }
        didSet {
            guard oldValue != self.groupLatencyLoading else { return }
            self.nodesInGroupLatencyTestCache = nil
        }
    }

    private var nodesInGroupLatencyTestCache: Set<String>?

    /// Members of every group whose latency test is in flight. Rows ask per render, so the union
    /// is built once per change of `groupLatencyLoading` or `proxyGroups`.
    var nodesInGroupLatencyTest: Set<String> {
        if let cached = self.nodesInGroupLatencyTestCache {
            return cached
        }
        var nodes: Set<String> = []
        if !self.groupLatencyLoading.isEmpty {
            for group in self.proxyGroups where self.groupLatencyLoading.contains(group.name) {
                nodes.formUnion(group.all)
            }
        }
        self.nodesInGroupLatencyTestCache = nodes
        return nodes
    }

    var isTestingAllGroupLatencies = false {
        willSet { self.publishChangeIfNeeded(current: self.isTestingAllGroupLatencies, next: newValue) }
    }

    var proxyLatencyTesting: Set<ProxyLatencyTestKey> = [] {
        willSet { self.publishChangeIfNeeded(current: self.proxyLatencyTesting, next: newValue) }
    }

    var proxyDelaySamples: [String: [Int]] = [:] {
        willSet { self.publishChangeIfNeeded(current: self.proxyDelaySamples, next: newValue) }
    }

    var proxyNodeTypes: [String: String] = [:] {
        willSet { self.publishChangeIfNeeded(current: self.proxyNodeTypes, next: newValue) }
        didSet { self.bumpNodeMetadataRevisionIfNeeded(old: oldValue, new: self.proxyNodeTypes) }
    }

    var proxyNodeDialerProxies: [String: String] = [:] {
        willSet { self.publishChangeIfNeeded(current: self.proxyNodeDialerProxies, next: newValue) }
        didSet { self.bumpNodeMetadataRevisionIfNeeded(old: oldValue, new: self.proxyNodeDialerProxies) }
    }

    var proxyNodeProtocolStacks: [String: [String]] = [:] {
        willSet { self.publishChangeIfNeeded(current: self.proxyNodeProtocolStacks, next: newValue) }
        didSet { self.bumpNodeMetadataRevisionIfNeeded(old: oldValue, new: self.proxyNodeProtocolStacks) }
    }

    /// Node name -> configured server address (domain or IP), read from the local config.
    var proxyNodeServers: [String: String] = [:] {
        willSet { self.publishChangeIfNeeded(current: self.proxyNodeServers, next: newValue) }
        didSet { self.bumpNodeMetadataRevisionIfNeeded(old: oldValue, new: self.proxyNodeServers) }
    }

    /// Memoized `protocolLayers(for:)` results; rows, list height and width all ask per node.
    private var protocolLayersCache: [String: [String]] = [:]

    func protocolLayers(for node: String) -> [String] {
        if let cached = self.protocolLayersCache[node] {
            return cached
        }
        let layers = self.resolveProtocolLayers(for: node)
        self.protocolLayersCache[node] = layers
        return layers
    }

    private func resolveProtocolLayers(for node: String) -> [String] {
        var layers = self.proxyNodeProtocolStacks[node] ?? []
        if layers.isEmpty {
            guard let typeText = self.proxyNodeTypes[node].trimmedNonEmpty else { return [] }
            return ProxyProtocolStackParser.buildLayers(
                from: typeText,
                extraDialerProxy: self.proxyNodeDialerProxies[node])
        }
        if let dialer = self.proxyNodeDialerProxies[node].trimmedNonEmpty {
            let viaTag = "via \(dialer)"
            if !layers.contains(where: { $0.caseInsensitiveCompare(viaTag) == .orderedSame }) {
                layers.append(viaTag)
            }
        }
        return layers
    }

    var isProxySyncing = false {
        willSet { self.publishChangeIfNeeded(current: self.isProxySyncing, next: newValue) }
    }

    var providerProxyCount = 0 {
        willSet { self.publishChangeIfNeeded(current: self.providerProxyCount, next: newValue) }
    }

    var providerRuleCount = 0 {
        willSet { self.publishChangeIfNeeded(current: self.providerRuleCount, next: newValue) }
    }

    var proxyProvidersDetail: [String: ProviderDetail] = [:] {
        willSet { self.publishChangeIfNeeded(current: self.proxyProvidersDetail, next: newValue) }
    }

    var sortedProxyProviderNames: [String] {
        self.proxyProvidersDetail.keys.sorted {
            $0.localizedCaseInsensitiveCompare($1) == .orderedAscending
        }
    }

    var providerUpdating: Set<String> = [] {
        willSet { self.publishChangeIfNeeded(current: self.providerUpdating, next: newValue) }
    }

    var providerRefreshStatus: ProviderRefreshStatus = .idle {
        willSet { self.publishChangeIfNeeded(current: self.providerRefreshStatus, next: newValue) }
    }

    var rulesCount = 0 {
        willSet { self.publishChangeIfNeeded(current: self.rulesCount, next: newValue) }
    }

    var ruleProviders: [String: ProviderDetail] = [:] {
        willSet { self.publishChangeIfNeeded(current: self.ruleProviders, next: newValue) }
    }

    var ruleItems: [RuleItem] = [] {
        willSet { self.publishChangeIfNeeded(current: self.ruleItems, next: newValue) }
    }

    var isRuleProvidersRefreshing = false {
        willSet { self.publishChangeIfNeeded(current: self.isRuleProvidersRefreshing, next: newValue) }
    }

    var isProxyProvidersRefreshing = false {
        willSet { self.publishChangeIfNeeded(current: self.isProxyProvidersRefreshing, next: newValue) }
    }

    private func bumpNodeMetadataRevisionIfNeeded<Value: Equatable>(old: Value, new: Value) {
        guard old != new else { return }
        self.nodeMetadataRevision &+= 1
        self.protocolLayersCache.removeAll(keepingCapacity: true)
    }

    private func publishChangeIfNeeded<Value: Equatable>(current: Value, next: Value) {
        guard current != next else { return }
        self.objectWillChange.send()
    }
}
