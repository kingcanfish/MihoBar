import AppKit
import SwiftUI

/// Turns off rubber-banding on the scroll view that contains it, and keeps it off.
///
/// In these panels a scroll gesture that stretches past an edge could not be reversed without
/// lifting the fingers. With rigid edges the gesture keeps working in both directions. SwiftUI
/// may restore its own elasticity when it updates the scroll view, so the setting is observed
/// and applied again.
private struct RigidScrollEdges: NSViewRepresentable {
    func makeNSView(context: Context) -> EdgeLockView {
        EdgeLockView()
    }

    func updateNSView(_ nsView: EdgeLockView, context: Context) {
        nsView.lockEdges()
    }

    final class EdgeLockView: NSView {
        private var observations: [NSKeyValueObservation] = []
        private weak var lockedScrollView: NSScrollView?

        override func viewDidMoveToSuperview() {
            super.viewDidMoveToSuperview()
            self.lockEdges()
        }

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            self.lockEdges()
        }

        func lockEdges() {
            guard let scrollView = self.enclosingScrollView else { return }
            Self.apply(to: scrollView)
            guard scrollView !== self.lockedScrollView else { return }

            self.lockedScrollView = scrollView
            self.observations = [
                scrollView.observe(\.verticalScrollElasticity) { scrollView, _ in
                    MainActor.assumeIsolated { Self.apply(to: scrollView) }
                },
                scrollView.observe(\.horizontalScrollElasticity) { scrollView, _ in
                    MainActor.assumeIsolated { Self.apply(to: scrollView) }
                },
            ]
        }

        private static func apply(to scrollView: NSScrollView) {
            if scrollView.verticalScrollElasticity != .none {
                scrollView.verticalScrollElasticity = .none
            }
            if scrollView.horizontalScrollElasticity != .none {
                scrollView.horizontalScrollElasticity = .none
            }
        }
    }
}

extension View {
    /// Apply to the content of a `ScrollView` to disable rubber-banding at its edges.
    func rigidScrollEdges() -> some View {
        background(RigidScrollEdges().frame(width: 0, height: 0).allowsHitTesting(false))
    }
}
