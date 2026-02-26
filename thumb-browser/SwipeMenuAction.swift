enum SwipeMenuAction: String {
    case newTab = "New Tab"
    case addBookmark = "Add to Bookmarks"
    case back = "Back"
    case settings = "Settings"

    var accessibilityIdentifier: String {
        switch self {
        case .newTab:
            return "SwipeMenu.newTab"
        case .addBookmark:
            return "SwipeMenu.addBookmark"
        case .back:
            return "SwipeMenu.back"
        case .settings:
            return "SwipeMenu.settings"
        }
    }
}
