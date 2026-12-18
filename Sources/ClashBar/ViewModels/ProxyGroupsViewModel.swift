import Foundation
import SwiftUI

struct NodePopoverWidthKey: Equatable {
    let nodes: [String]
    let showsProtocolStack: Bool
    let showsServerAddress: Bool
    let metadataRevision: Int
}

@MainActor
final class ProxyGroupsViewModel: ObservableObject {
    @Published var currentTab: RootTab = .proxy
    @Published private(set) var filteredProxyGroups: [ProxyGroup] = []

    /// Memoized node-popover widths; measuring every node name is too costly to redo per render.
    private var nodePopoverWidthCache: [String: (key: NodePopoverWidthKey, width: CGFloat)] = [:]

    func nodePopoverWidth(group: String, key: NodePopoverWidthKey, compute: () -> CGFloat) -> CGFloat {
        if let cached = self.nodePopoverWidthCache[group], cached.key == key {
            return cached.width
        }
        let width = compute()
        self.nodePopoverWidthCache[group] = (key, width)
        return width
    }

    func syncCurrentTab(_ tab: RootTab) {
        self.currentTab = tab
    }

    func updateFilteredProxyGroups(from groups: [ProxyGroup], hideHiddenGroups: Bool, currentMode: CoreMode) {
        let nextGroups = groups.filter { group in
            guard currentMode == .global || group.name.caseInsensitiveCompare("GLOBAL") != .orderedSame else {
                return false
            }
            return !hideHiddenGroups || group.hidden != true
        }
        guard nextGroups != self.filteredProxyGroups else { return }
        self.filteredProxyGroups = nextGroups
    }
}
