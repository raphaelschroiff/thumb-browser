enum SwipeMenuAction: String {
    case newTab = "New Tab"
    case addBookmark = "Add to Bookmarks"
    case back = "Back"
    case forward = "Forward"
    case allTabs = "All Tabs"
    case settings = "Settings"

    var accessibilityIdentifier: String {
        "SwipeMenu.\(self)"
    }
}
