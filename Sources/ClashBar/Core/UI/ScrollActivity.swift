import AppKit
import SwiftUI

/// Whether a scroll view is scrolling right now.
///
/// A plain reference rather than an observable object: views consult it from event handlers
/// (such as hover) without re-rendering when a scroll starts or stops.
@MainActor
final class ScrollActivity {
    fileprivate(set) var isScrolling = false
}

/// Keeps a `ScrollActivity` in step with the scroll view that contains it.
///
/// A trackpad gesture (momentum included) is reported by the live-scroll notifications. A mouse
/// wheel posts none, so any movement of the visible region also counts, until it has been still
/// for `idleDelay`.
private struct ScrollActivityObserver: NSViewRepresentable {
    let activity: ScrollActivity

    func makeNSView(context: Context) -> ObserverView {
        ObserverView(activity: self.activity)
    }

    func updateNSView(_ nsView: ObserverView, context: Context) {
        nsView.activity = self.activity
        nsView.attach()
    }

    final class ObserverView: NSView {
        private static let idleDelay: TimeInterval = 0.15

        var activity: ScrollActivity
        private weak var observedScrollView: NSScrollView?
        private var isLiveScrolling = false
        private var lastScrollTime: TimeInterval = 0
        private var lastOrigin: NSPoint?
        private var idleCheckPending = false

        init(activity: ScrollActivity) {
            self.activity = activity
            super.init(frame: .zero)
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            if self.window == nil {
                self.detach()
            } else {
                self.attach()
            }
        }

        func attach() {
            guard let scrollView = self.enclosingScrollView, scrollView !== self.observedScrollView else { return }
            self.detach()
            self.observedScrollView = scrollView

            let center = NotificationCenter.default
            center.addObserver(
                self,
                selector: #selector(self.liveScrollWillStart),
                name: NSScrollView.willStartLiveScrollNotification,
                object: scrollView)
            center.addObserver(
                self,
                selector: #selector(self.liveScrollDidEnd),
                name: NSScrollView.didEndLiveScrollNotification,
                object: scrollView)

            let clipView = scrollView.contentView
            clipView.postsBoundsChangedNotifications = true
            self.lastOrigin = clipView.bounds.origin
            center.addObserver(
                self,
                selector: #selector(self.visibleRegionDidChange(_:)),
                name: NSView.boundsDidChangeNotification,
                object: clipView)
        }

        private func detach() {
            if let scrollView = self.observedScrollView {
                let center = NotificationCenter.default
                center.removeObserver(self, name: NSScrollView.willStartLiveScrollNotification, object: scrollView)
                center.removeObserver(self, name: NSScrollView.didEndLiveScrollNotification, object: scrollView)
                center.removeObserver(self, name: NSView.boundsDidChangeNotification, object: scrollView.contentView)
            }
            NSObject.cancelPreviousPerformRequests(withTarget: self)
            self.observedScrollView = nil
            self.isLiveScrolling = false
            self.idleCheckPending = false
            self.lastOrigin = nil
            self.activity.isScrolling = false
        }

        @objc private func liveScrollWillStart() {
            self.isLiveScrolling = true
            self.activity.isScrolling = true
        }

        @objc private func liveScrollDidEnd() {
            self.isLiveScrolling = false
            self.noteScroll()
        }

        @objc private func visibleRegionDidChange(_ notification: Notification) {
            guard let clipView = notification.object as? NSClipView else { return }
            // Resizing the popover changes the bounds too; only a moved origin is a scroll.
            let origin = clipView.bounds.origin
            guard origin != self.lastOrigin else { return }
            self.lastOrigin = origin
            self.noteScroll()
        }

        private func noteScroll() {
            self.lastScrollTime = ProcessInfo.processInfo.systemUptime
            self.activity.isScrolling = true
            self.scheduleIdleCheck(after: Self.idleDelay)
        }

        private func scheduleIdleCheck(after delay: TimeInterval) {
            guard !self.idleCheckPending else { return }
            self.idleCheckPending = true
            self.perform(#selector(self.checkIdle), with: nil, afterDelay: delay)
        }

        @objc private func checkIdle() {
            self.idleCheckPending = false
            // The end of a live scroll schedules its own check.
            guard !self.isLiveScrolling else { return }
            let remaining = Self.idleDelay - (ProcessInfo.processInfo.systemUptime - self.lastScrollTime)
            if remaining > 0.01 {
                self.scheduleIdleCheck(after: remaining)
                return
            }
            self.activity.isScrolling = false
        }
    }
}

extension EnvironmentValues {
    /// The scroll activity of the list a view sits in, if that list tracks one.
    @Entry var scrollActivity: ScrollActivity?
}

extension View {
    /// Apply to the content of a `ScrollView` to keep `activity` in step with its scrolling.
    func tracksScrollActivity(_ activity: ScrollActivity) -> some View {
        background(ScrollActivityObserver(activity: activity).frame(width: 0, height: 0).allowsHitTesting(false))
    }
}
