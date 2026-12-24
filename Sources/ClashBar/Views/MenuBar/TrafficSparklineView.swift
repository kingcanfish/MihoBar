import SwiftUI

// swiftlint:disable:next type_name
private typealias T = MenuBarLayoutTokens

/// Recent rate of one traffic direction. Each direction gets its own chart and scale, so a small upload
/// stays readable next to a large download; the caller shows the peak that the full height stands for.
struct TrafficSparklineView: View {
    let values: [Int64]
    let tint: Color

    private static let lineWidth: CGFloat = 1.5
    private static let endDotDiameter: CGFloat = 5

    var body: some View {
        GeometryReader { geo in
            let points = self.points(in: geo.size)

            ZStack {
                self.baselinePath(in: geo.size)
                    .stroke(self.nativeSeparator, lineWidth: T.stroke)

                self.areaPath(through: points, baselineY: self.baselineY(in: geo.size))
                    .fill(
                        LinearGradient(
                            colors: [self.tint.opacity(0.38), self.tint.opacity(0.04)],
                            startPoint: .top,
                            endPoint: .bottom))

                self.linePath(through: points)
                    .stroke(
                        self.tint,
                        style: StrokeStyle(lineWidth: Self.lineWidth, lineCap: .round, lineJoin: .round))

                if let last = points.last {
                    Circle()
                        .fill(self.tint)
                        .frame(width: Self.endDotDiameter, height: Self.endDotDiameter)
                        .position(last)
                }
            }
        }
        .accessibilityHidden(true)
    }

    private func baselineY(in size: CGSize) -> CGFloat {
        size.height - Self.endDotDiameter / 2
    }

    private func points(in size: CGSize) -> [CGPoint] {
        let inset = Self.endDotDiameter / 2
        let baselineY = self.baselineY(in: size)
        let plotHeight = max(1, baselineY - inset)
        let step = max(0, size.width - inset) / CGFloat(TrafficSparklineScale.maxPoints - 1)
        let scale = TrafficSparklineScale(peak: self.values.max() ?? 0)

        return self.values.enumerated().map { index, value in
            let offsetFromRight = CGFloat(self.values.count - 1 - index)
            return CGPoint(
                x: size.width - inset - offsetFromRight * step,
                y: baselineY - scale.ratio(for: value) * plotHeight)
        }
    }

    private func baselinePath(in size: CGSize) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: 0, y: self.baselineY(in: size)))
        path.addLine(to: CGPoint(x: size.width, y: self.baselineY(in: size)))
        return path
    }

    /// Monotone cubic curve: smooth, but never rises above a peak or dips below the baseline.
    private func linePath(through points: [CGPoint]) -> Path {
        var path = Path()
        guard let first = points.first else { return path }
        path.move(to: first)

        let slopes = zip(points, points.dropFirst()).map { ($1.y - $0.y) / max($1.x - $0.x, .ulpOfOne) }
        for index in slopes.indices {
            let start = points[index]
            let end = points[index + 1]
            let third = (end.x - start.x) / 3
            let startTangent = index == 0 ? 0 : self.tangent(slopes[index - 1], slopes[index])
            let endTangent = index == slopes.count - 1 ? 0 : self.tangent(slopes[index], slopes[index + 1])
            path.addCurve(
                to: end,
                control1: CGPoint(x: start.x + third, y: start.y + startTangent * third),
                control2: CGPoint(x: end.x - third, y: end.y - endTangent * third))
        }
        return path
    }

    /// Harmonic mean of the neighboring slopes, flat at local extremes.
    private func tangent(_ previous: CGFloat, _ next: CGFloat) -> CGFloat {
        guard previous * next > 0 else { return 0 }
        return 2 * previous * next / (previous + next)
    }

    private func areaPath(through points: [CGPoint], baselineY: CGFloat) -> Path {
        guard let first = points.first, let last = points.last else { return Path() }
        var path = self.linePath(through: points)
        path.addLine(to: CGPoint(x: last.x, y: baselineY))
        path.addLine(to: CGPoint(x: first.x, y: baselineY))
        path.closeSubpath()
        return path
    }
}

private struct TrafficSparklineScale {
    static let maxPoints = 60
    /// Smallest full-height rate, so idle keep-alive traffic is not blown up into tall spikes.
    private static let minimumPeak: Double = 4 * 1024

    private let peak: Double

    init(peak: Int64) {
        self.peak = max(Self.minimumPeak, Double(peak))
    }

    /// Square-root scale: one burst does not flatten the rest of the minute into the baseline.
    func ratio(for value: Int64) -> CGFloat {
        CGFloat((max(0, Double(value)) / self.peak).squareRoot())
    }
}
