import SwiftUI

// swiftlint:disable:next type_name
private typealias T = MenuBarLayoutTokens

/// Traffic summary at the top of the proxy tab. Kept as its own view so the once-per-second
/// traffic updates re-render only this card instead of the whole proxy tab (groups, node popover).
struct ProxyTrafficOverviewView: LocalizedView {
    @EnvironmentObject var trafficStore: TrafficStore
    @EnvironmentObject var connectionsStore: ConnectionsStore

    var body: some View {
        VStack(spacing: T.space4) {
            HStack(spacing: T.space8 + T.space6) {
                self.trafficColumn(
                    symbol: "arrow.up",
                    rate: self.trafficStore.traffic.up,
                    total: self.trafficStore.displayUpTotal,
                    history: self.trafficStore.trafficHistoryUp,
                    color: trafficUploadTint)

                self.trafficColumn(
                    symbol: "arrow.down",
                    rate: self.trafficStore.traffic.down,
                    total: self.trafficStore.displayDownTotal,
                    history: self.trafficStore.trafficHistoryDown,
                    color: trafficDownloadTint)
            }

            HStack(spacing: T.space8 + T.space6) {
                Text("\(self.tr("ui.tab.connections")) \(self.connectionsStore.connectionsCount)")
                Text(
                    "\(self.tr("app.stream.label.memory")) \(ValueFormatter.bytesInteger(self.trafficStore.memory.inuse))")
                Spacer(minLength: 0)
            }
            .font(.app(size: T.FontSize.caption))
            .monospacedDigit()
            .foregroundStyle(nativeSecondaryLabel)
            .lineLimit(1)
        }
        .padding(.horizontal, T.space6)
        .padding(.vertical, T.space4)
        .groupedSection()
    }

    private func trafficColumn(
        symbol: String,
        rate: Int64,
        total: Int64,
        history: [Int64],
        color: Color) -> some View
    {
        VStack(alignment: .leading, spacing: T.space2) {
            HStack(spacing: T.space4) {
                Image(systemName: symbol)
                    .font(.system(size: T.FontSize.caption, weight: .bold))
                    .foregroundStyle(color)
                Text(ValueFormatter.speed(rate))
                    .font(.app(size: T.FontSize.callout, weight: .semibold))
                    .foregroundStyle(nativePrimaryLabel)
                Spacer(minLength: 0)
                Text(ValueFormatter.bytesOrDash(total))
                    .font(.app(size: T.FontSize.caption))
                    .foregroundStyle(nativeSecondaryLabel)
            }

            Text(self.tr("ui.traffic.peak", ValueFormatter.speed(history.max() ?? 0)))
                .font(.app(size: T.FontSize.caption))
                .foregroundStyle(nativeSecondaryLabel)

            TrafficSparklineView(values: history, tint: color)
                .frame(height: 36)
        }
        .monospacedDigit()
        .lineLimit(1)
        .minimumScaleFactor(T.minimumScale)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
