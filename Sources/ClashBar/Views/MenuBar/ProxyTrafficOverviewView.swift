import SwiftUI

// swiftlint:disable:next type_name
private typealias T = MenuBarLayoutTokens

/// Traffic summary at the top of the proxy tab. Kept as its own view so the once-per-second
/// traffic updates re-render only this card instead of the whole proxy tab (groups, node popover).
struct ProxyTrafficOverviewView: TranslatingView {
    @EnvironmentObject var appViewModel: AppViewModel
    @EnvironmentObject var trafficStore: TrafficStore
    @EnvironmentObject var connectionsStore: ConnectionsStore

    var body: some View {
        VStack(spacing: T.space4) {
            HStack(spacing: T.space6) {
                self.trafficRateMetric(
                    symbol: "arrow.up",
                    rate: ValueFormatter.speed(self.trafficStore.traffic.up),
                    total: ValueFormatter.bytesOrDash(self.trafficStore.displayUpTotal),
                    color: trafficUploadTint)
                    .frame(maxWidth: .infinity, alignment: .leading)

                self.trafficRateMetric(
                    symbol: "arrow.down",
                    rate: ValueFormatter.speed(self.trafficStore.traffic.down),
                    total: ValueFormatter.bytesOrDash(self.trafficStore.displayDownTotal),
                    color: trafficDownloadTint)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }

            TrafficSparklineView(
                upValues: self.trafficStore.trafficHistoryUp,
                downValues: self.trafficStore.trafficHistoryDown)
                .frame(height: 30)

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

    func trafficRateMetric(symbol: String, rate: String, total: String, color: Color) -> some View {
        HStack(spacing: T.space4) {
            Image(systemName: symbol)
                .font(.system(size: T.FontSize.caption, weight: .bold))
                .foregroundStyle(color)
            Text(rate)
                .font(.app(size: T.FontSize.callout, weight: .semibold))
                .foregroundStyle(nativePrimaryLabel)
            Text(total)
                .font(.app(size: T.FontSize.caption))
                .foregroundStyle(nativeSecondaryLabel)
        }
        .monospacedDigit()
        .lineLimit(1)
        .minimumScaleFactor(T.minimumScale)
    }
}
