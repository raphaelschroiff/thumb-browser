import SwiftUI

struct SwipeMenuItem: Identifiable, Hashable {
    let id: UUID
    let title: String
    let systemImage: String
    let action: SwipeMenuAction

    init(id: UUID = UUID(), title: String, systemImage: String, action: SwipeMenuAction) {
        self.id = id
        self.title = title
        self.systemImage = systemImage
        self.action = action
    }

    nonisolated static let defaultLeftItems: [SwipeMenuItem] = [
        SwipeMenuItem(title: "New Tab", systemImage: "plus.square.on.square", action: .newTab),
        SwipeMenuItem(title: "Add to Bookmarks", systemImage: "bookmark", action: .addBookmark),
        SwipeMenuItem(title: "Back", systemImage: "arrow.left", action: .back),
        SwipeMenuItem(title: "Settings", systemImage: "gearshape", action: .settings)
    ]

    nonisolated static let defaultRightItems: [SwipeMenuItem] = [
        SwipeMenuItem(title: "New Tab", systemImage: "plus.square.on.square", action: .newTab),
        SwipeMenuItem(title: "Add to Bookmarks", systemImage: "bookmark", action: .addBookmark),
        SwipeMenuItem(title: "Forward", systemImage: "arrow.right", action: .forward),
        SwipeMenuItem(title: "Settings", systemImage: "gearshape", action: .settings)
    ]
}
