import AppKit

/// Tracks whether any scroll view is being scrolled (gesture or momentum), so hover-driven UI
/// can hold back until the scroll settles.
@MainActor
final class LiveScrollTracker {
    static let shared = LiveScrollTracker()

    private var activeScrollCount = 0
    private var lastActivity: TimeInterval = 0

    /// A missed end notification must not block hover UI forever.
    private static let staleAfter: TimeInterval = 3
    private static let settleDelay: TimeInterval = 0.15

    var isScrolling: Bool {
        let idle = ProcessInfo.processInfo.systemUptime - self.lastActivity
        if self.activeScrollCount > 0 {
            return idle < Self.staleAfter
        }
        return idle < Self.settleDelay
    }

    private init() {
        self.observe(NSScrollView.willStartLiveScrollNotification) { $0.activeScrollCount += 1 }
        self.observe(NSScrollView.didLiveScrollNotification) { _ in }
        self.observe(NSScrollView.didEndLiveScrollNotification) {
            $0.activeScrollCount = max(0, $0.activeScrollCount - 1)
        }
    }

    private func observe(_ name: Notification.Name, update: @escaping @MainActor (LiveScrollTracker) -> Void) {
        NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                update(self)
                self.lastActivity = ProcessInfo.processInfo.systemUptime
            }
        }
    }
}
