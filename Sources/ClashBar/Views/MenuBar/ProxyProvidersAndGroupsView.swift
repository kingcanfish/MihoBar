import SwiftUI

// swiftlint:disable:next type_name
private typealias T = MenuBarLayoutTokens

extension ProxyTabView {
    var proxyProvidersSection: some View {
        let providers = proxyStore.sortedProxyProviderNames

        return VStack(alignment: .leading, spacing: T.space2) {
            self.nodesSectionHeader(
                tr("ui.section.proxy_providers"),
                count: "\(providers.count)")
            {
                let label = tr(isProxyProvidersCollapsed ? "ui.action.expand" : "ui.action.collapse")
                HStack(spacing: T.space2) {
                    if !providers.isEmpty {
                        self.compactTopIcon(
                            "arrow.clockwise",
                            label: tr("ui.action.update_all_proxy_providers"),
                            isLoading: proxyStore.isProxyProvidersRefreshing,
                            size: 22)
                        {
                            await appViewModel.refreshAllProxyProviders()
                        }
                    }

                    Button {
                        withAnimation(.easeInOut(duration: 0.16)) {
                            isProxyProvidersCollapsed.toggle()
                        }
                    } label: {
                        Image(systemName: isProxyProvidersCollapsed ? "chevron.right" : "chevron.down")
                    }
                    .buttonStyle(IconButtonStyle(size: 22, showsRestingFill: false))
                    .accessibilityLabel(label)
                    .help(label)
                }
            }

            if providers.isEmpty {
                emptyCard(tr("ui.empty.proxy_providers"))
            } else if !isProxyProvidersCollapsed {
                VStack(spacing: T.space2) {
                    ForEach(providers, id: \.self) { name in
                        self.proxyProviderRow(name: name, detail: proxyStore.proxyProvidersDetail[name])
                    }
                }
                .groupedSection()
            }
        }
    }

    func proxyProviderRow(name: String, detail: ProviderDetail?) -> some View {
        let nodeCount = detail?.proxies?.count ?? 0
        let updatedText = ValueFormatter.relativeTime(from: detail?.updatedAt)
        let expireSeconds = detail?.subscriptionInfo?.expire
        let expireText = ValueFormatter.daysUntilExpiryShort(from: expireSeconds)
        let expiresSoon = expireSeconds
            .map { $0 > 0 && Double($0) - Date().timeIntervalSince1970 < 15 * 86400 } ?? false
        let expireColor: Color = expiresSoon ? nativeWarning : nativeSecondaryLabel
        let upload = detail?.subscriptionInfo?.upload
        let download = detail?.subscriptionInfo?.download
        let total = detail?.subscriptionInfo?.total
        let usedRatio: Double? = {
            guard let total, total > 0, let upload, let download else { return nil }
            let used = upload + download
            return min(max(Double(used) / Double(total), 0), 1)
        }()
        let rowHorizontalPadding = T.space6
        let isUpdating = proxyStore.providerUpdating.contains(name)
        let updateTimeWidth: CGFloat = 56

        let hasSubscription = detail?.subscriptionInfo != nil

        return VStack(alignment: .leading, spacing: T.space6) {
            HStack(alignment: .center, spacing: T.space6) {
                Image(systemName: "externaldrive")
                    .font(.system(size: T.FontSize.callout, weight: .regular))
                    .foregroundStyle(nativeSecondaryLabel)
                    .frame(width: T.rowLeadingIcon, height: T.rowLeadingIcon)

                HStack(alignment: .center, spacing: T.space4) {
                    HStack(alignment: .center, spacing: T.space4) {
                        Text(name)
                            .font(.app(size: T.FontSize.body, weight: .semibold))
                            .foregroundStyle(nativePrimaryLabel)
                            .lineLimit(1)
                            .layoutPriority(1)

                        Text("\(nodeCount)")
                            .font(.app(size: T.FontSize.caption, weight: .medium))
                            .monospacedDigit()
                            .foregroundStyle(nativeSecondaryLabel)
                            .fixedSize()
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    Text(updatedText)
                        .font(.app(size: T.FontSize.caption, weight: .regular))
                        .foregroundStyle(nativeSecondaryLabel)
                        .lineLimit(1)
                        .frame(width: updateTimeWidth, alignment: .trailing)
                }
                .frame(maxWidth: .infinity)

                self.providerActionButton(.refresh, isLoading: isUpdating) {
                    await appViewModel.updateProxyProvider(name: name)
                }
            }

            if hasSubscription {
                VStack(alignment: .leading, spacing: T.space2) {
                    HStack(spacing: 0) {
                        Text(expireText)
                            .font(.app(size: T.FontSize.caption, weight: .regular))
                            .foregroundStyle(expireColor)
                        Spacer(minLength: T.space4)
                        if let upload, let download, let total {
                            let used = upload + download
                            let quotaText =
                                "\(ValueFormatter.bytesCompactNoSpace(used)) / " +
                                "\(ValueFormatter.bytesCompactNoSpace(total))"
                            Text(quotaText)
                                .font(.app(size: T.FontSize.caption, weight: .regular))
                                .monospacedDigit()
                                .foregroundStyle(nativeSecondaryLabel)
                                .lineLimit(1)
                        }
                    }

                    if let usedRatio {
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(NeutralFill.track)
                                Capsule()
                                    .fill(usedRatio >= 0.9 ? nativeCritical.opacity(T.Opacity.solid)
                                        : usedRatio >= 0.75 ? nativeWarning.opacity(T.Opacity.solid)
                                        : nativeSecondaryLabel)
                                    .frame(width: geo.size.width * usedRatio)
                            }
                        }
                        .frame(height: T.space4)
                    }
                }
                .padding(.leading, T.rowLeadingIcon + T.space6)
                .padding(.trailing, 22 + T.space6)
            }
        }
        .padding(.horizontal, rowHorizontalPadding)
        .padding(.vertical, T.space4)
    }

    enum ProviderAction {
        case healthcheck
        case refresh

        var symbol: String {
            switch self {
            case .healthcheck: "bolt"
            case .refresh: "arrow.clockwise"
            }
        }

        var labelKey: String {
            switch self {
            case .healthcheck: "ui.action.test_latency"
            case .refresh: "ui.action.refresh"
            }
        }
    }

    func providerActionButton(
        _ kind: ProviderAction,
        isLoading: Bool = false,
        action: @escaping () async -> Void) -> some View
    {
        self.compactAsyncIconButton(
            symbol: kind.symbol,
            label: tr(kind.labelKey),
            isLoading: isLoading,
            size: 22,
            showsRestingFill: kind == .refresh,
            action: action)
    }

    var proxyGroupsSection: some View {
        let groups = rootViewModel.filteredProxyGroups

        return VStack(alignment: .leading, spacing: T.space2) {
            self.nodesSectionHeader(
                tr("ui.section.proxy_groups"),
                count: "\(groups.count)")
            {
                HStack(spacing: T.space2) {
                    self.compactTopIcon(
                        "arrow.up.arrow.down",
                        label: tr("ui.action.sort_nodes_by_latency"),
                        isOn: sortGroupNodesByLatency,
                        size: 22)
                    {
                        sortGroupNodesByLatency.toggle()
                    }

                    self.compactTopIcon(
                        "chart.bar",
                        label: tr("ui.action.show_latency_history"),
                        isOn: showLatencyHistory,
                        size: 22)
                    {
                        showLatencyHistory.toggle()
                    }

                    self.compactTopIcon(
                        "eye",
                        label: tr("ui.action.show_hidden_proxy_groups"),
                        isOn: !hideHiddenProxyGroups,
                        size: 22)
                    {
                        hideHiddenProxyGroups.toggle()
                    }

                    self.compactTopIcon(
                        "bolt",
                        label: tr("ui.action.test_latency"),
                        isLoading: proxyStore.isTestingAllGroupLatencies,
                        size: 22)
                    {
                        await appViewModel.refreshAllGroupLatencies(includeHiddenGroups: !hideHiddenProxyGroups)
                    }
                }
            }

            if groups.isEmpty {
                emptyCard(tr("ui.empty.proxy_groups"))
            } else {
                VStack(spacing: 0) {
                    ForEach(groups, id: \.name) { group in
                        self.proxyGroupInlineRow(group)
                    }
                }
                .groupedSection()
            }
        }
    }

    func proxyGroupInlineRow(_ group: ProxyGroup) -> some View {
        let currentNode = group.now ?? tr("ui.common.na")
        let delaySamples = appViewModel.delaySamples(
            group: group.name,
            node: currentNode,
            fallbackToGroupHistory: true)
        let delayValue = delaySamples.last
        let delayText = appViewModel.delayText(
            group: group.name,
            node: currentNode,
            fallbackToGroupHistory: true)
        let iconURL = self.proxyGroupIconURL(group)
        let hasLeadingIcon = iconURL != nil
        let rowHorizontalPadding = T.space6
        let rowVerticalPadding: CGFloat = 2
        let isLatencyLoading = proxyStore.groupLatencyLoading.contains(group.name)

        return AttachedPopoverMenu(
            width: self.nodePopoverContentWidth(group),
            allowsKeyFocus: true,
            scrollsContent: false)
        { isHovered in
            GeometryReader { geo in
                let columns = self.proxyGroupMainColumnWidths(
                    totalWidth: geo.size.width,
                    hasLeadingIcon: hasLeadingIcon)
                HStack(spacing: T.space1) {
                    if let iconURL {
                        self.proxyGroupLeadingIcon(iconURL)
                    }

                    Text(group.name)
                        .font(.app(size: T.FontSize.body, weight: .medium))
                        .foregroundStyle(nativePrimaryLabel)
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .minimumScaleFactor(T.minimumScale)
                        .frame(width: columns.name, alignment: .leading)

                    Text(currentNode)
                        .font(.app(size: T.FontSize.caption, weight: .regular))
                        .foregroundStyle(nativeSecondaryLabel)
                        .lineLimit(1)
                        .truncationMode(.middle)
                        .minimumScaleFactor(T.minimumScale)
                        .frame(width: columns.current, alignment: .leading)

                    Group {
                        if delayValue != nil {
                            delayBadge(
                                samples: delaySamples,
                                fallbackText: delayText,
                                showsHistory: showLatencyHistory)
                        } else {
                            Text(delayText)
                                .font(.app(size: T.FontSize.caption, weight: .regular))
                                .foregroundStyle(latencyColor(delayValue))
                                .lineLimit(1)
                                .minimumScaleFactor(T.minimumScale)
                        }
                    }
                    // Dimmed while re-testing: the number shown is the previous result.
                    .opacity(isLatencyLoading ? 0.45 : 1)
                    .frame(width: columns.delay, alignment: .trailing)

                    // Chevron at rest hints "opens node list"; hovering swaps in the latency test action.
                    ZStack {
                        if isHovered || isLatencyLoading {
                            self.providerActionButton(.healthcheck, isLoading: isLatencyLoading) {
                                await appViewModel.refreshGroupLatency(group)
                            }
                        } else {
                            Image(systemName: "chevron.right")
                                .font(.system(size: T.FontSize.caption - 1, weight: .semibold))
                                .foregroundStyle(nativeTertiaryLabel)
                        }
                    }
                    .frame(width: 22)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            }
            .frame(height: 22)
            .padding(.leading, rowHorizontalPadding)
            .padding(.trailing, T.space1)
            .padding(.vertical, rowVerticalPadding)
            .background(nativeHoverRowBackground(isHovered))
        } content: { dismiss in
            ProxyGroupNodesPopoverContent(
                groupName: group.name,
                nodes: {
                    sortGroupNodesByLatency
                        ? self.sortedGroupNodes(group)
                        : self.defaultGroupNodes(group)
                },
                selectedNode: group.now,
                locateSelectedLabel: tr("ui.action.locate_selected_node"),
                searchPlaceholder: tr("ui.placeholder.search_nodes"),
                clearSearchLabel: tr("ui.action.clear_search"),
                emptyText: tr("ui.common.na"),
                noMatchText: tr("ui.empty.proxy_nodes.no_match"),
                nodeType: { proxyStore.proxyNodeTypes[$0].trimmedNonEmpty },
                nodeProtocolLayers: { proxyStore.protocolLayers(for: $0) },
                nodeServer: { proxyStore.proxyNodeServers[$0] },
                showsProtocolStack: showNodeProtocolStack,
                showsServerAddress: showNodeServerAddress,
                dismiss: dismiss,
                leading: {
                    if let iconURL {
                        self.proxyGroupLeadingIcon(iconURL)
                    }
                },
                trailing: {
                    self.nodePopoverHeaderControls(group)
                },
                row: { node in
                    let nodeSamples = appViewModel.delaySamples(group: group.name, node: node)
                    let nodeDelay = nodeSamples.last
                    ProxyGroupPopoverNodeItem(
                        title: node,
                        typeText: proxyStore.proxyNodeTypes[node].trimmedNonEmpty,
                        protocolLayers: proxyStore.protocolLayers(for: node),
                        showProtocolStack: showNodeProtocolStack,
                        serverAddress: showNodeServerAddress ? proxyStore.proxyNodeServers[node] : nil,
                        copyAddressHint: tr("ui.action.copy_node_server"),
                        copiedText: tr("ui.feedback.copied"),
                        onCopyAddress: { appViewModel.copyProxyNodeServer($0) },
                        delayText: appViewModel.delayText(group: group.name, node: node),
                        delaySamples: nodeSamples,
                        delayColor: latencyColor(nodeDelay),
                        isTesting: appViewModel.isProxyLatencyTesting(group: group.name, node: node),
                        selected: node == group.now,
                        testLatencyLabel: tr("ui.action.test_latency"),
                        showLatencyHistory: showLatencyHistory,
                        onTestLatency: {
                            await appViewModel.refreshProxyLatency(group: group.name, node: node)
                        },
                        action: {
                            dismiss()
                            Task { await appViewModel.switchProxy(group: group.name, target: node) }
                        })
                        .equatable()
                })
        }
    }

    func nodePopoverHeaderControls(_ group: ProxyGroup) -> some View {
        HStack(spacing: T.space2) {
            self.compactTopIcon(
                "square.stack.3d.up",
                label: tr(showNodeProtocolStack
                    ? "ui.action.hide_protocol_stack"
                    : "ui.action.show_protocol_stack"),
                isOn: showNodeProtocolStack,
                size: 22)
            {
                showNodeProtocolStack.toggle()
            }

            self.compactTopIcon(
                "server.rack",
                label: tr(showNodeServerAddress
                    ? "ui.action.hide_node_server"
                    : "ui.action.show_node_server"),
                isOn: showNodeServerAddress,
                size: 22)
            {
                showNodeServerAddress.toggle()
            }

            self.providerActionButton(
                .healthcheck,
                isLoading: proxyStore.groupLatencyLoading.contains(group.name))
            {
                await appViewModel.refreshGroupLatency(group)
            }
            .help(tr("ui.action.test_latency"))
        }
    }

    /// Width of the node popover, sized up front from the longest node name so the popover opens
    /// at its final width (a width that settles after opening made it jump sideways).
    func nodePopoverContentWidth(_ group: ProxyGroup) -> CGFloat {
        let key = NodePopoverWidthKey(
            nodes: group.all,
            showsProtocolStack: self.showNodeProtocolStack,
            showsServerAddress: self.showNodeServerAddress,
            metadataRevision: proxyStore.nodeMetadataRevision)
        return rootViewModel.nodePopoverWidth(group: group.name, key: key) {
            self.measureNodePopoverContentWidth(group)
        }
    }

    private func measureNodePopoverContentWidth(_ group: ProxyGroup) -> CGFloat {
        let nameFont = NSFont.systemFont(ofSize: T.FontSize.body, weight: .semibold)
        let typeFont = NSFont.systemFont(ofSize: T.FontSize.caption, weight: .medium)
        let stackFont = NSFont.systemFont(ofSize: 10, weight: .semibold)
        func textWidth(_ text: String, _ font: NSFont) -> CGFloat {
            ceil((text as NSString).size(withAttributes: [.font: font]).width)
        }

        var widest: CGFloat = 0
        for node in group.all {
            var rowWidth = textWidth(node, nameFont)
            let layers = proxyStore.protocolLayers(for: node)
            let server = self.showNodeServerAddress ? proxyStore.proxyNodeServers[node] : nil
            if (self.showNodeProtocolStack && !layers.isEmpty) || server != nil {
                var detail = self.showNodeProtocolStack
                    ? layers
                    : [proxyStore.proxyNodeTypes[node].trimmedNonEmpty].compactMap(\.self)
                if let server {
                    detail.append(server)
                }
                rowWidth = max(rowWidth, textWidth(detail.joined(separator: " · "), stackFont))
            } else if let type = proxyStore.proxyNodeTypes[node].trimmedNonEmpty {
                // Badge: text + horizontal padding + spacing before it.
                rowWidth += textWidth(type, typeFont) + T.space4 * 2 + T.space1
            }
            widest = max(widest, rowWidth)
        }

        // Row chrome: padding, selection mark, spacings, latency column and test slot.
        let chrome: CGFloat = T.space4 * 2 + 11 + T.space1 * 3 + 50 + T.space2 + 20
        let slack: CGFloat = 12
        return min(max(widest + chrome + slack, T.nodePopoverMinWidth), T.nodePopoverMaxWidth)
    }

    func proxyGroupMainColumnWidths(
        totalWidth: CGFloat,
        hasLeadingIcon: Bool) -> (name: CGFloat, current: CGFloat, delay: CGFloat)
    {
        let iconWidth: CGFloat = hasLeadingIcon ? T.rowLeadingIcon : 0
        let actionWidth: CGFloat = 22
        let spacingCount: CGFloat = hasLeadingIcon ? 4 : 3
        let spacing = T.space1 * spacingCount
        let available = max(0, totalWidth - iconWidth - actionWidth - spacing)
        let name = floor(available * 0.38)
        let delay = floor(available * 0.18)
        let current = max(0, available - name - delay)
        return (name, current, delay)
    }

    func proxyGroupLeadingIcon(_ iconURL: URL) -> some View {
        ProxyGroupIconView(url: iconURL)
            .frame(
                width: T.rowLeadingIcon,
                height: T.rowLeadingIcon,
                alignment: .center)
    }

    func proxyGroupIconURL(_ group: ProxyGroup) -> URL? {
        guard let icon = group.icon else { return nil }
        return URL(string: icon)
    }

    func nodesSectionHeader(
        _ title: String,
        count: String? = nil,
        @ViewBuilder trailing: () -> some View = { EmptyView() }) -> some View
    {
        HStack(spacing: T.space6) {
            Text(title)
                .font(.app(size: T.FontSize.caption, weight: .semibold))
                .foregroundStyle(nativeSecondaryLabel)

            if let count {
                Text(count)
                    .font(.app(size: T.FontSize.caption, weight: .medium))
                    .monospacedDigit()
                    .foregroundStyle(nativeSecondaryLabel)
                    .padding(.horizontal, T.space6)
                    .padding(.vertical, T.space1)
                    .background(nativeBadgeCapsule())
            }

            Spacer(minLength: 0)
            trailing()
        }
        .frame(maxWidth: .infinity, minHeight: 26, alignment: .leading)
        .padding(.leading, T.space8)
        .padding(.trailing, T.space4)
    }

    func orderedUniqueNames(_ names: [String]) -> [String] {
        var seen: Set<String> = []
        var ordered: [String] = []
        ordered.reserveCapacity(names.count)
        for name in names where !name.isEmpty {
            if seen.insert(name).inserted {
                ordered.append(name)
            }
        }
        return ordered
    }

    func sortedGroupNodes(_ group: ProxyGroup) -> [String] {
        self.sortedNodes(names: group.all, latencyForNode: { appViewModel.delayValue(group: group.name, node: $0) })
    }

    func defaultGroupNodes(_ group: ProxyGroup) -> [String] {
        let unique = self.orderedUniqueNames(group.all)
        guard appViewModel.hideUnavailableProxyNodes else { return unique }
        return unique.filter { self.isProxyNodeAvailable(appViewModel.delayValue(group: group.name, node: $0)) }
    }

    private func sortedNodes(names: [String], latencyForNode: (String) -> Int?) -> [String] {
        // Resolve each latency once; the comparator would otherwise look it up per comparison.
        var entries = self.orderedUniqueNames(names).map { (name: $0, latency: latencyForNode($0)) }
        if appViewModel.hideUnavailableProxyNodes {
            entries.removeAll { !self.isProxyNodeAvailable($0.latency) }
        }
        entries.sort { lhs, rhs in
            let cmp = self.compareLatency(lhs: lhs.latency, rhs: rhs.latency, ascending: true)
            if cmp != .orderedSame {
                return cmp == .orderedAscending
            }
            return lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
        }
        return entries.map(\.name)
    }
}

@MainActor
private final class FrozenNodeList: ObservableObject {
    let nodes: [String]

    init(nodes: [String]) {
        self.nodes = nodes
    }
}

private struct ProxyGroupNodesPopoverContent<Leading: View, Trailing: View, Row: View>: View {
    let groupName: String
    let selectedNode: String?
    let locateSelectedLabel: String
    let searchPlaceholder: String
    let clearSearchLabel: String
    let emptyText: String
    let noMatchText: String
    let nodeType: (String) -> String?
    let nodeProtocolLayers: (String) -> [String]
    let nodeServer: (String) -> String?
    let showsProtocolStack: Bool
    let showsServerAddress: Bool
    let dismiss: () -> Void
    let leading: () -> Leading
    let trailing: () -> Trailing
    let row: (String) -> Row

    /// Resolved once when the popover opens: the order stays put while it is open. `StateObject`
    /// evaluates its initial value lazily, so the (sorting) provider does not rerun per parent render.
    @StateObject private var frozenNodeList: FrozenNodeList

    private var frozenNodes: [String] {
        self.frozenNodeList.nodes
    }

    @State private var searchText: String = ""
    @State private var topChromeHeight: CGFloat = 0
    @State private var listContentHeight: CGFloat = 0
    @State private var locateRequest = 0
    /// Rows skip hover highlighting while the list scrolls. Not observed: starting or stopping a
    /// scroll re-renders nothing.
    @State private var scrollActivity = ScrollActivity()
    @FocusState private var isSearchFocused: Bool

    init(
        groupName: String,
        nodes: @escaping () -> [String],
        selectedNode: String?,
        locateSelectedLabel: String,
        searchPlaceholder: String,
        clearSearchLabel: String,
        emptyText: String,
        noMatchText: String,
        nodeType: @escaping (String) -> String?,
        nodeProtocolLayers: @escaping (String) -> [String],
        nodeServer: @escaping (String) -> String?,
        showsProtocolStack: Bool,
        showsServerAddress: Bool,
        dismiss: @escaping () -> Void,
        @ViewBuilder leading: @escaping () -> Leading,
        @ViewBuilder trailing: @escaping () -> Trailing,
        @ViewBuilder row: @escaping (String) -> Row)
    {
        self.groupName = groupName
        self.selectedNode = selectedNode
        self.locateSelectedLabel = locateSelectedLabel
        self.searchPlaceholder = searchPlaceholder
        self.clearSearchLabel = clearSearchLabel
        self.emptyText = emptyText
        self.noMatchText = noMatchText
        self.nodeType = nodeType
        self.nodeProtocolLayers = nodeProtocolLayers
        self.nodeServer = nodeServer
        self.showsProtocolStack = showsProtocolStack
        self.showsServerAddress = showsServerAddress
        self.dismiss = dismiss
        self.leading = leading
        self.trailing = trailing
        self.row = row
        self._frozenNodeList = StateObject(wrappedValue: FrozenNodeList(nodes: nodes()))
    }

    private var searchTokens: [Substring] {
        self.searchText.trimmed.split(whereSeparator: \.isWhitespace)
    }

    private var isFiltering: Bool {
        !self.searchTokens.isEmpty
    }

    private var filteredNodes: [String] {
        let tokens = self.searchTokens
        guard !tokens.isEmpty else { return self.frozenNodes }
        return self.frozenNodes.filter { node in
            let typeText = self.nodeType(node)
            let layers = self.nodeProtocolLayers(node)
            let server = self.showsServerAddress ? self.nodeServer(node) : nil
            return tokens.allSatisfy { token in
                node.localizedCaseInsensitiveContains(token)
                    || (typeText?.localizedCaseInsensitiveContains(token) == true)
                    || layers.contains(where: { $0.localizedCaseInsensitiveContains(token) })
                    || (server?.localizedCaseInsensitiveContains(token) == true)
            }
        }
    }

    private var countBadgeText: String {
        if self.isFiltering {
            return "\(self.filteredNodes.count)/\(self.frozenNodes.count)"
        }
        return "\(self.frozenNodes.count)"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                self.headerSection
                self.searchBarSection

                Divider()
                    .overlay(self.nativeSeparator)
                    .padding(.bottom, T.space1)
            }
            .reportHeight { height in
                self.topChromeHeight = height
                self.publishPreferredHeight()
            }

            ScrollViewReader { proxy in
                ScrollView(.vertical) {
                    self.nodesListContent
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .rigidScrollEdges()
                        .tracksScrollActivity(self.scrollActivity)
                        .environment(\.scrollActivity, self.scrollActivity)
                        .reportHeight { height in
                            self.listContentHeight = height
                            self.publishPreferredHeight()
                        }
                }
                .scrollIndicators(.never)
                .onChange(of: self.locateRequest) { _ in
                    guard let target = self.locatableSelectedNode else { return }
                    withAnimation(.easeOut(duration: 0.2)) {
                        proxy.scrollTo(target, anchor: .center)
                    }
                }
            }
        }
        .onChange(of: self.searchText) { text in
            SideAttachedPopoverFocus.setHasPendingInput(!text.isEmpty)
        }
        .onExitCommand {
            if !self.searchText.isEmpty {
                self.searchText = ""
            } else {
                self.dismiss()
            }
        }
    }

    /// The selected node, if it exists in this group's node list.
    private var locatableSelectedNode: String? {
        guard let selected = self.selectedNode, self.frozenNodes.contains(selected) else { return nil }
        return selected
    }

    /// Scrolls the list to the selected node, clearing the search first when it filters that node out.
    private func locateSelectedNode() {
        guard let target = self.locatableSelectedNode else { return }
        if !self.filteredNodes.contains(target) {
            self.searchText = ""
        }
        // Defer to the next runloop so a cleared search has re-rendered the full list before scrolling.
        DispatchQueue.main.async {
            self.locateRequest &+= 1
        }
    }

    private func publishPreferredHeight() {
        guard self.topChromeHeight > 0, self.listContentHeight > 0 else { return }
        SideAttachedPopoverFocus.updatePreferredContentHeight(self.topChromeHeight + self.listContentHeight)
    }

    private var headerSection: some View {
        HStack(spacing: T.space1) {
            self.leading()

            Text(self.groupName)
                .font(.app(size: T.FontSize.body, weight: .semibold))
                .foregroundStyle(self.nativePrimaryLabel)
                .lineLimit(1)

            Text(self.countBadgeText)
                .font(.app(size: T.FontSize.caption, weight: .medium))
                .monospacedDigit()
                .foregroundStyle(self.nativeSecondaryLabel)
                .padding(.horizontal, T.space4)
                .padding(.vertical, T.space1)
                .background(self.nativeBadgeCapsule())

            Spacer(minLength: 0)

            HStack(spacing: T.space2) {
                if self.locatableSelectedNode != nil {
                    self.compactTopIcon(
                        "scope",
                        label: self.locateSelectedLabel,
                        size: 22)
                    {
                        self.locateSelectedNode()
                    }
                }

                self.trailing()
            }
        }
        .padding(.horizontal, T.space4)
        .padding(.bottom, T.space4)
    }

    private var searchBarSection: some View {
        let shape = RoundedRectangle(cornerRadius: 6, style: .continuous)

        return HStack(spacing: T.space4) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: T.FontSize.caption, weight: .medium))
                .foregroundStyle(self.nativeSecondaryLabel)
                .onTapGesture {
                    SideAttachedPopoverFocus.requestKeyFocus()
                    self.isSearchFocused = true
                }

            TextField(self.searchPlaceholder, text: self.$searchText)
                .textFieldStyle(.plain)
                .font(.app(size: T.FontSize.callout))
                .foregroundStyle(self.nativePrimaryLabel)
                .focused(self.$isSearchFocused)
                .onChange(of: self.isSearchFocused) { focused in
                    if focused {
                        SideAttachedPopoverFocus.requestKeyFocus()
                    }
                }

            if !self.searchText.isEmpty {
                Button {
                    self.searchText = ""
                    SideAttachedPopoverFocus.requestKeyFocus()
                    self.isSearchFocused = true
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: T.FontSize.caption, weight: .medium))
                        .foregroundStyle(self.nativeTertiaryLabel)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(self.clearSearchLabel)
                .help(self.clearSearchLabel)
            }
        }
        .padding(.horizontal, T.space6)
        .frame(height: 24)
        .background(shape.fill(NeutralFill.track))
        .overlay(
            shape.strokeBorder(
                self.isSearchFocused ? self.nativeAccent : NeutralFill.hairline,
                lineWidth: self.isSearchFocused ? 1.5 : T.stroke))
        .animation(.easeOut(duration: 0.12), value: self.isSearchFocused)
        .padding(.horizontal, T.space4)
        .padding(.bottom, T.space4)
    }

    @ViewBuilder
    private var nodesListContent: some View {
        let nodes = self.filteredNodes
        if nodes.isEmpty {
            Text(self.frozenNodes.isEmpty ? self.emptyText : self.noMatchText)
                .font(.app(size: T.FontSize.caption, weight: .regular))
                .foregroundStyle(self.nativeSecondaryLabel)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, T.space6)
                .padding(.vertical, T.space4)
        } else {
            // Lazy: large groups hold hundreds of rows. The total height is computed up front
            // because a lazy stack only estimates it, and the popover sizes itself from this value.
            LazyVStack(spacing: 0) {
                ForEach(nodes, id: \.self) { node in
                    self.row(node)
                        .id(node)
                }
            }
            .frame(height: self.listHeight(for: nodes), alignment: .top)
        }
    }

    private func listHeight(for nodes: [String]) -> CGFloat {
        guard self.showsProtocolStack || self.showsServerAddress else {
            return CGFloat(nodes.count) * ProxyGroupPopoverNodeItem.outerHeight(showsDetailRow: false)
        }
        return nodes.reduce(0) { total, node in
            let showsDetailRow = (self.showsProtocolStack && !self.nodeProtocolLayers(node).isEmpty)
                || (self.showsServerAddress && self.nodeServer(node) != nil)
            return total + ProxyGroupPopoverNodeItem.outerHeight(showsDetailRow: showsDetailRow)
        }
    }
}

private struct ProxyGroupPopoverNodeItem: View, Equatable {
    /// Compares displayed data only. The closures are rebuilt on every parent render but always
    /// target the same group/node, so unchanged rows can skip their body.
    nonisolated static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.title == rhs.title
            && lhs.typeText == rhs.typeText
            && lhs.protocolLayers == rhs.protocolLayers
            && lhs.showProtocolStack == rhs.showProtocolStack
            && lhs.serverAddress == rhs.serverAddress
            && lhs.copyAddressHint == rhs.copyAddressHint
            && lhs.copiedText == rhs.copiedText
            && lhs.delayText == rhs.delayText
            && lhs.delaySamples == rhs.delaySamples
            && lhs.delayColor == rhs.delayColor
            && lhs.isTesting == rhs.isTesting
            && lhs.selected == rhs.selected
            && lhs.testLatencyLabel == rhs.testLatencyLabel
            && lhs.showLatencyHistory == rhs.showLatencyHistory
    }

    let title: String
    let typeText: String?
    let protocolLayers: [String]
    let showProtocolStack: Bool
    /// Configured server address shown after the protocol; nil when hidden or unknown.
    let serverAddress: String?
    let copyAddressHint: String
    let copiedText: String
    let onCopyAddress: (String) -> Void
    let delayText: String
    let delaySamples: [Int]
    let delayColor: Color
    let isTesting: Bool
    let selected: Bool
    let testLatencyLabel: String
    /// Passed in rather than read per row: each `@AppStorage` observes the defaults on its own.
    let showLatencyHistory: Bool
    let onTestLatency: () async -> Void
    let action: () -> Void

    @Environment(\.scrollActivity) private var scrollActivity
    @State private var isHovered = false
    @State private var isAddressHovered = false
    @State private var showsCopiedFeedback = false
    @State private var copiedFeedbackTask: Task<Void, Never>?

    private var delayValue: Int? {
        self.delaySamples.last
    }

    /// Second line: the protocol stack (or just the type when the stack is hidden), then the address.
    private var showsDetailRow: Bool {
        (self.showProtocolStack && !self.protocolLayers.isEmpty) || self.serverAddress != nil
    }

    private var detailLayers: [String] {
        if self.showProtocolStack {
            return self.protocolLayers
        }
        return [self.typeText].compactMap(\.self)
    }

    private var rowHeight: CGFloat {
        self.showsDetailRow ? T.rowHeight : T.compactRowHeight
    }

    private static let verticalPadding: CGFloat = T.space1

    /// Full height one row occupies in the list (content plus vertical padding).
    static func outerHeight(showsDetailRow: Bool) -> CGFloat {
        (showsDetailRow ? T.rowHeight : T.compactRowHeight) + self.verticalPadding * 2
    }

    var body: some View {
        HStack(spacing: T.space1) {
            Button(action: self.action) {
                HStack(alignment: .center, spacing: T.space1) {
                    Image(systemName: self.selected ? "checkmark.circle.fill" : "circle")
                        .font(.app(size: T.FontSize.caption, weight: .semibold))
                        .foregroundStyle(self
                            .selected ? self.nativeAccent : self.nativeTertiaryLabel)
                        .frame(width: 11, alignment: .center)

                    if self.showsDetailRow {
                        VStack(alignment: .leading, spacing: 1) {
                            MarqueeText(
                                text: self.title,
                                font: .app(size: T.FontSize.body, weight: self.selected ? .semibold : .medium),
                                color: self.selected ? self.nativePrimaryLabel : self.nativeSecondaryLabel,
                                isActive: self.isHovered)

                            self.detailLine
                        }
                    } else {
                        // Fixed popover width: long names truncate and scroll on hover instead of
                        // widening the popover (which shifted it sideways while it settled).
                        MarqueeText(
                            text: self.title,
                            font: .app(size: T.FontSize.body, weight: self.selected ? .semibold : .medium),
                            color: self.selected ? self.nativePrimaryLabel : self.nativeSecondaryLabel,
                            isActive: self.isHovered)

                        if let typeText = self.typeText {
                            Text(typeText)
                                .font(.app(size: T.FontSize.caption, weight: .medium))
                                .foregroundStyle(self.selected ? self.nativePrimaryLabel.opacity(0.72) : self
                                    .nativeSecondaryLabel
                                    .opacity(0.82))
                                .lineLimit(1)
                                .fixedSize()
                                .padding(.horizontal, T.space4)
                                .padding(.vertical, T.space1)
                                .background(
                                    RoundedRectangle(cornerRadius: T.cornerRadius, style: .continuous)
                                        .fill(Color(nsColor: .quaternaryLabelColor)
                                            .opacity(self.selected ? 0.18 : 0.1)))
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(PressableButtonStyle())

            self.latencyControl
        }
        .frame(height: self.rowHeight)
        .padding(.horizontal, T.space4)
        .padding(.vertical, Self.verticalPadding)
        .background(
            RoundedRectangle(cornerRadius: T.cornerRadius, style: .continuous)
                .fill(self.rowBackground))
        .onContinuousHover { self.updateHover($0) }
        .onDisappear { self.copiedFeedbackTask?.cancel() }
    }

    /// Rows that slide under a still pointer during a scroll do not light up, so scrolling does not
    /// re-render each row it passes. The first pointer move after the scroll stops highlights the
    /// row underneath, which is why this tracks continuous hover rather than enter and exit only.
    private func updateHover(_ phase: HoverPhase) {
        switch phase {
        case .active:
            guard !self.isHovered, self.scrollActivity?.isScrolling != true else { return }
            self.isHovered = true
        case .ended:
            if self.isHovered {
                self.isHovered = false
            }
            // The address stops tracking hover with its row, so it never sees its own exit.
            if self.isAddressHovered {
                self.isAddressHovered = false
            }
        }
    }

    private var detailSeparatorColor: Color {
        self.nativeTertiaryLabel.opacity(0.8)
    }

    private var detailLine: some View {
        let layers = self.detailLayers
        return HStack(spacing: 0) {
            if !layers.isEmpty {
                self.protocolStackText(layers)
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .layoutPriority(1)
            }

            if let address = self.serverAddress {
                if !layers.isEmpty {
                    Text(" · ")
                        .font(.app(size: 10, weight: .medium))
                        .foregroundColor(self.detailSeparatorColor)
                        .fixedSize()
                }
                self.serverAddressButton(address)
            }
        }
    }

    /// Long addresses truncate in the middle; clicking copies the full address.
    private func serverAddressButton(_ address: String) -> some View {
        let baseColor = self.selected ? self.nativeSecondaryLabel : self.nativeSecondaryLabel.opacity(0.76)
        return Button {
            self.onCopyAddress(address)
            self.copiedFeedbackTask?.cancel()
            self.showsCopiedFeedback = true
            self.copiedFeedbackTask = Task { @MainActor in
                try? await Task.sleep(nanoseconds: 1_200_000_000)
                guard !Task.isCancelled else { return }
                self.showsCopiedFeedback = false
            }
        } label: {
            Text(self.showsCopiedFeedback ? self.copiedText : address)
                .font(.app(size: 10, weight: .medium))
                .foregroundColor(self.showsCopiedFeedback || (self.isHovered && self.isAddressHovered)
                    ? self.nativeAccent
                    : baseColor)
                .lineLimit(1)
                .truncationMode(.middle)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .modifier(AddressHoverTracking(
            isEnabled: self.isHovered,
            tooltip: "\(self.copyAddressHint): \(address)",
            isHovered: self.$isAddressHovered))
        .accessibilityLabel("\(self.copyAddressHint): \(address)")
    }

    private func protocolStackText(_ layers: [String]) -> Text {
        let primaryColor = self.selected ? self.nativePrimaryLabel.opacity(0.78) : self.nativeSecondaryLabel
        let detailColor = self.selected ? self.nativeSecondaryLabel : self.nativeSecondaryLabel.opacity(0.76)
        let separatorColor = self.detailSeparatorColor

        return layers.enumerated().reduce(Text("")) { partial, item in
            let (index, layer) = item
            let layerText = Text(layer)
                .font(.app(size: 10, weight: index == 0 ? .semibold : .medium))
                .foregroundColor(index == 0 ? primaryColor : detailColor)
            if index == 0 {
                return layerText
            }
            let separator = Text(" · ")
                .font(.app(size: 10, weight: .medium))
                .foregroundColor(separatorColor)
            return partial + separator + layerText
        }
    }

    /// The latency stays visible; the test action sits in its own trailing slot (shown on hover)
    /// instead of replacing the number, so you can read the result while re-testing.
    var latencyControl: some View {
        HStack(spacing: T.space2) {
            self.delayMetricView
                .opacity(self.isTesting ? 0.45 : 1)
                .frame(width: 50, alignment: .trailing)

            ZStack {
                if self.isTesting {
                    ProgressView()
                        .controlSize(.mini)
                } else if self.isHovered {
                    Button {
                        Task { await self.onTestLatency() }
                    } label: {
                        Image(systemName: "bolt")
                    }
                    .buttonStyle(IconButtonStyle(size: 20, showsRestingFill: false))
                    .help(self.testLatencyLabel)
                    .accessibilityLabel(self.testLatencyLabel)
                }
            }
            .frame(width: 20, height: 20)
        }
    }

    var rowBackground: Color {
        if self.selected {
            return self.nativeAccent.opacity(T.Opacity.tint)
        }
        if self.isHovered {
            return InteractiveFill.neutral(hovered: true, pressed: false)
        }
        return .clear
    }

    @ViewBuilder
    var delayMetricView: some View {
        if self.delayValue != nil {
            self.delayBadge(
                samples: self.delaySamples,
                fallbackText: self.delayText,
                showsHistory: self.showLatencyHistory)
        } else {
            Text(self.delayText)
                .font(.app(size: T.FontSize.caption, weight: .regular))
                .foregroundStyle(self.delayColor)
                .lineLimit(1)
                .minimumScaleFactor(T.minimumScale)
        }
    }
}

/// The address's own hover tracking and tooltip exist only while its row is hovered: a long list
/// would otherwise keep one tracking area and one tooltip view per row, built as each scrolls in.
private struct AddressHoverTracking: ViewModifier {
    let isEnabled: Bool
    let tooltip: String
    @Binding var isHovered: Bool

    func body(content: Content) -> some View {
        if self.isEnabled {
            content
                .onHover { self.isHovered = $0 }
                .help(self.tooltip)
        } else {
            content
        }
    }
}

extension View {
    fileprivate func delayBadge(samples: [Int], fallbackText: String, showsHistory: Bool) -> some View {
        let value = samples.last ?? 0
        return HStack(alignment: .center, spacing: 5) {
            LatencySignalBars(samples: samples, showsHistory: showsHistory)
            Text(value == 0 ? fallbackText : "\(value)")
                .font(.system(size: T.FontSize.caption, weight: .medium, design: .monospaced))
                .foregroundStyle(self.nativePrimaryLabel)
                .lineLimit(1)
        }
    }
}

private struct LatencySignalBars: View {
    let samples: [Int]
    let showsHistory: Bool

    private static let barCount = ProxyDelayHistory.limit
    private static let barWidth: CGFloat = 2
    private static let barSpacing: CGFloat = 1.5
    private static let heights: [CGFloat] = [4, 7, 10, 13]

    private var firstVisibleIndex: Int {
        self.showsHistory ? 0 : Self.barCount - 1
    }

    var body: some View {
        HStack(alignment: .bottom, spacing: Self.barSpacing) {
            ForEach(self.firstVisibleIndex..<Self.barCount, id: \.self) { index in
                RoundedRectangle(cornerRadius: 0.75, style: .continuous)
                    .fill(self.barColor(at: index))
                    .frame(width: Self.barWidth, height: Self.heights[index])
            }
        }
        .frame(height: Self.heights.last, alignment: .bottom)
        .accessibilityHidden(true)
    }

    private func barColor(at index: Int) -> Color {
        let offset = Self.barCount - self.samples.count
        let sampleIndex = index - offset
        guard sampleIndex >= 0, sampleIndex < self.samples.count else {
            return Color(nsColor: .quaternaryLabelColor).opacity(0.35)
        }
        return self.latencyColor(self.samples[sampleIndex])
    }
}
