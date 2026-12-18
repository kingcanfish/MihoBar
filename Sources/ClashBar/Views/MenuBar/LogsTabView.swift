import SwiftUI

// swiftlint:disable:next type_name
private typealias T = MenuBarLayoutTokens

private struct LogFilterGroupConfiguration<Item: Hashable> {
    let symbol: String
    let allTitle: String
    let allSelected: Bool
    let selectAll: () -> Void
    let items: [Item]
    let itemTitle: (Item) -> String
    let itemSelected: (Item) -> Bool
    let toggleItem: (Item) -> Void
}

struct LogsTabView: TranslatingView {
    @EnvironmentObject var appViewModel: AppViewModel
    @EnvironmentObject var logsStore: LogsStore
    @StateObject private var viewModel = LogsViewModel()

    var body: some View {
        let logs = self.viewModel.visibleLogs

        return VStack(alignment: .leading, spacing: T.space6) {
            self.logsControlCard(filteredCount: logs.count)

            if logs.isEmpty {
                emptyCard(self.tr("ui.empty.logs"))
            } else {
                LazyVStack(alignment: .leading, spacing: 0) {
                    SeparatedForEach(data: logs, id: \.id, separator: nativeSeparator) { log in
                        self.logEntryRow(log)
                            .padding(.horizontal, T.space4)
                            .padding(.vertical, T.space4)
                    }
                }
            }
        }
        .onAppear { self.refreshData() }
        .onChange(of: self.logsStore.errorLogs) { _ in self.refreshData() }
        .onChange(of: self.viewModel.selectedSources) { _ in self.refreshData() }
        .onChange(of: self.viewModel.selectedLevels) { _ in self.refreshData() }
        .onChange(of: self.viewModel.searchText) { _ in self.refreshData() }
    }

    private func refreshData() {
        self.viewModel.updateVisibleLogs(
            from: self.logsStore.errorLogs,
            searchTextContent: { log in self.logSearchTextContent(for: log) },
            normalizedLevel: { level in self.normalizedLogLevel(level) },
            levelFilter: { level in self.logLevelFilter(level) })
    }

    func logsControlCard(filteredCount: Int) -> some View {
        self.tabControlCard {
            HStack(spacing: T.space6) {
                self.logsSourceFilterButtons

                Spacer(minLength: 0)

                self.coreLogLevelMenu

                self.fractionSummaryBadge(current: filteredCount, total: self.logsStore.errorLogs.count)
            }
            self.logsSecondaryControlRow
            self.filterTextField(self.tr("ui.placeholder.search_logs"), text: self.$viewModel.searchText)
        }
    }

    var logsSecondaryControlRow: some View {
        HStack(spacing: T.space6) {
            self.logsLevelFilterButtons

            Spacer(minLength: 0)

            self.compactTopIcon(
                "doc.on.doc",
                label: self.tr("ui.action.copy_all_logs"))
            {
                self.appViewModel.copyAllLogs()
            }
            .help(self.tr("ui.action.copy_all_logs"))
            .disabled(self.logsStore.errorLogs.isEmpty)

            self.compactTopIcon(
                "trash",
                label: self.tr("ui.action.clear_all_logs"),
                role: .destructive,
                warning: true)
            {
                self.appViewModel.clearAllLogs()
            }
            .help(self.tr("ui.action.clear_all_logs"))
            .disabled(self.logsStore.errorLogs.isEmpty)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    var logsSourceFilterButtons: some View {
        self.logFilterGroup(.init(
            symbol: "line.3.horizontal.decrease.circle",
            allTitle: self.tr("ui.log_source.all"),
            allSelected: false,
            selectAll: { self.viewModel.selectedSources = [] },
            items: AppLogSource.allCases,
            itemTitle: { self.logSourcePresentation($0).label },
            itemSelected: { self.viewModel.selectedSources.contains($0) },
            toggleItem: { self.viewModel.toggleSource($0) }))
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    var coreLogLevelMenu: some View {
        let current = ConfigLogLevel(rawValue: self.appViewModel.stringValue(for: .logLevel)) ?? .info
        return ChipMenu(title: current.rawValue, symbol: "text.alignleft") {
            ForEach(ConfigLogLevel.allCases, id: \.rawValue) { level in
                Button {
                    Task { await self.appViewModel.applyEditableCoreSetting(.logLevel, to: level.rawValue) }
                } label: {
                    if current == level {
                        Label(level.rawValue, systemImage: "checkmark")
                    } else {
                        Text(level.rawValue)
                    }
                }
            }
        }
        .fixedSize()
        .help(self.tr("ui.settings.log_level"))
    }

    var logsLevelFilterButtons: some View {
        self.logFilterGroup(.init(
            symbol: "slider.horizontal.3",
            allTitle: self.tr("ui.log_filter.all"),
            allSelected: false,
            selectAll: { self.viewModel.selectedLevels = [] },
            items: LogLevelFilter.allCases,
            itemTitle: { self.tr($0.titleKey) },
            itemSelected: { self.viewModel.selectedLevels.contains($0) },
            toggleItem: { self.viewModel.toggleLevel($0) }))
    }

    private func logFilterGroup(
        _ configuration: LogFilterGroupConfiguration<some Hashable>) -> some View
    {
        HStack(spacing: T.space2) {
            Image(systemName: configuration.symbol)
                .font(.app(size: T.FontSize.caption, weight: .semibold))
                .foregroundStyle(nativeTertiaryLabel)

            self.filterChip(
                title: configuration.allTitle,
                selected: configuration.allSelected,
                action: configuration.selectAll)

            ForEach(configuration.items, id: \.self) { item in
                self.filterChip(
                    title: configuration.itemTitle(item),
                    selected: configuration.itemSelected(item),
                    action: { configuration.toggleItem(item) })
            }
        }
    }

    func logEntryRow(_ log: AppErrorLogEntry) -> some View {
        let level = self.normalizedLogLevel(log.level)
        let sourceInfo = self.logSourcePresentation(log.source)
        let levelInfo = self.logLevelPresentation(level)
        let parsed = self.parseLogMessage(log.message)
        let tone = levelInfo.color
        let symbol = levelInfo.symbol

        return HStack(alignment: .center, spacing: T.space6) {
            Image(systemName: symbol)
                .font(.app(size: T.FontSize.caption, weight: .semibold))
                .foregroundStyle(tone)
                .frame(width: T.rowLeadingIcon, height: T.rowLeadingIcon)

            VStack(alignment: .leading, spacing: T.space2) {
                HStack(spacing: T.space2) {
                    Text(sourceInfo.label)
                        .font(.app(size: T.FontSize.caption, weight: .semibold))
                        .foregroundStyle(sourceInfo.color)

                    if let protocolTag = parsed.protocolTag {
                        self.logMetadataSeparator
                        Text(protocolTag)
                            .font(.app(size: T.FontSize.caption, weight: .semibold))
                            .foregroundStyle(parsed.protocolColor)
                    }

                    self.logMetadataSeparator
                    Text(ValueFormatter.dateTime(log.timestamp))
                        .font(.app(size: T.FontSize.caption, weight: .regular))
                        .foregroundStyle(nativeSecondaryLabel)
                        .lineLimit(1)
                }

                Text(parsed.mainText)
                    .font(.appMono(size: T.FontSize.caption, weight: .regular))
                    .foregroundStyle(nativePrimaryLabel)
                    .fixedSize(horizontal: false, vertical: true)

                if let detailText = parsed.detailText {
                    Text(detailText)
                        .font(.app(size: T.FontSize.caption, weight: .regular))
                        .foregroundStyle(nativeSecondaryLabel)
                        .lineLimit(2)
                        .padding(.leading, T.space6)
                        .overlay(alignment: .leading) {
                            Rectangle()
                                .fill(tone.opacity(T.Opacity.tint))
                                .frame(width: T.space1)
                        }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .contextMenu {
            Button {
                self.appViewModel.copyLogMessage(log)
            } label: {
                Label(self.tr("ui.action.copy_log_message"), systemImage: "doc.on.doc")
            }

            Button {
                self.appViewModel.copyLogEntry(log)
            } label: {
                Label(self.tr("ui.action.copy_log_entry"), systemImage: "doc.plaintext")
            }
        }
    }

    var logMetadataSeparator: some View {
        Text("•")
            .font(.app(size: T.FontSize.caption, weight: .regular))
            .foregroundStyle(nativeTertiaryLabel)
    }

    func normalizedLogLevel(_ raw: String) -> String {
        let lower = raw.trimmed.lowercased()
        if lower.contains("error") || lower.contains("err") {
            return "ERROR"
        }
        if lower.contains("warn") {
            return "WARNING"
        }
        return "INFO"
    }

    func logSourcePresentation(_ source: AppLogSource) -> (label: String, color: Color) {
        switch source {
        case .clashbar:
            (self.tr("ui.log_source.clashbar"), nativeSecondaryLabel)
        case .mihomo:
            (self.tr("ui.log_source.mihomo"), nativeSecondaryLabel)
        }
    }

    func logLevelPresentation(_ normalizedLevel: String)
        -> (filter: LogLevelFilter, label: String, color: Color, symbol: String)
    {
        let filter = self.logLevelFilter(normalizedLevel)
        switch filter {
        case .error:
            return (
                LogLevelFilter.error,
                self.tr("ui.log_filter.error"),
                nativeCritical.opacity(T.Opacity.solid),
                "exclamationmark.octagon.fill")
        case .warning:
            return (
                LogLevelFilter.warning,
                self.tr("ui.log_filter.warning"),
                nativeWarning.opacity(T.Opacity.solid),
                "exclamationmark.triangle.fill")
        case .info:
            return (
                LogLevelFilter.info,
                self.tr("ui.log_filter.info"),
                nativeSecondaryLabel,
                "info.circle.fill")
        }
    }

    func logLevelFilter(_ normalizedLevel: String) -> LogLevelFilter {
        switch normalizedLevel {
        case "ERROR":
            .error
        case "WARNING":
            .warning
        default:
            .info
        }
    }

    func parseLogMessage(_ raw: String)
    -> (protocolTag: String?, protocolColor: Color, mainText: String, detailText: String?) {
        // Protocol tags stay neutral: orange and green already mean warning and healthy elsewhere,
        // and the tag text says which protocol it is.
        let protocolColor = nativeSecondaryLabel
        guard let parts = self.parsedLogMessageParts(raw) else {
            return (nil, protocolColor, self.tr("ui.common.na"), nil)
        }
        return (parts.protocolTag, protocolColor, parts.mainText, parts.detailText)
    }

    /// Visible rows re-render on every log batch; the three regex passes run once per message.
    private func parsedLogMessageParts(_ raw: String) -> ParsedLogMessage? {
        if let cached = ParsedLogMessage.cache[raw] {
            return cached
        }

        var message = raw.trimmed
        if message.isEmpty {
            return nil
        }

        if let extracted = firstRegexCapture(in: message, regex: CachedLogRegex.msgField), !extracted.isEmpty {
            message = extracted
        }

        var detailText: String?
        if let trailingBracket = firstRegexCapture(in: message, regex: CachedLogRegex.trailingBracket) {
            detailText = trailingBracket
            message = message.replacingOccurrences(of: trailingBracket, with: "").trimmed
        }

        var protocolTag: String?
        if let tag = firstRegexCapture(in: message, regex: CachedLogRegex.protocolTag) {
            protocolTag = tag
            message = message.replacingOccurrences(of: tag, with: "").trimmed
        }

        if message.isEmpty {
            message = raw.trimmed
        }
        let parsed = ParsedLogMessage(protocolTag: protocolTag, mainText: message, detailText: detailText)
        if ParsedLogMessage.cache.count >= ParsedLogMessage.cacheLimit {
            ParsedLogMessage.cache.removeAll(keepingCapacity: true)
        }
        ParsedLogMessage.cache[raw] = parsed
        return parsed
    }

    func firstRegexCapture(in text: String, regex: NSRegularExpression?) -> String? {
        guard let regex else { return nil }
        let nsText = text as NSString
        let range = NSRange(location: 0, length: nsText.length)
        guard let match = regex.firstMatch(in: text, options: [], range: range), match.numberOfRanges > 1 else {
            return nil
        }
        let captureRange = match.range(at: 1)
        guard captureRange.location != NSNotFound else { return nil }
        return nsText.substring(with: captureRange)
    }

    func logSearchTextContent(for log: AppErrorLogEntry) -> String {
        let source = self.logSourcePresentation(log.source).label
        let level = self.normalizedLogLevel(log.level)
        let time = ValueFormatter.dateTime(log.timestamp)
        let message = log.message
        return "\(source) \(level) \(time) \(message)"
    }
}

private struct ParsedLogMessage {
    static let cacheLimit = 1024
    @MainActor static var cache: [String: ParsedLogMessage] = [:]

    let protocolTag: String?
    let mainText: String
    let detailText: String?
}

private enum CachedLogRegex {
    static let msgField = try? NSRegularExpression(pattern: #"msg="([^"]+)""#, options: [])
    static let trailingBracket = try? NSRegularExpression(pattern: #"(?:\s|^)(\[[^\[\]]+\])\s*$"#, options: [])
    static let protocolTag = try? NSRegularExpression(pattern: #"(\[(?:TCP|UDP|DNS|HTTP|HTTPS)\])"#, options: [])
}
