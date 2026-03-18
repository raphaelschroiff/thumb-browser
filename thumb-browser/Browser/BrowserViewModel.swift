import Foundation
import Observation

@MainActor
@Observable
final class BrowserViewModel {
    let tabManager: TabManager
    var isPresentingNewTabOverlay = false
    var isPresentingAllTabsView = false
    var newTabQuery = ""

    init(initialTabs: [BrowserTab]? = nil, activeTabID: UUID? = nil) {
        tabManager = TabManager(initialTabs: initialTabs, activeTabID: activeTabID)
        if initialTabs == nil || initialTabs?.isEmpty == true {
            isPresentingNewTabOverlay = true
        }
    }

    // MARK: - Forwarding properties

    var tabs: [BrowserTab] { tabManager.tabs }
    var activeTabID: BrowserTab.ID {
        get { tabManager.activeTabID }
        set { tabManager.activeTabID = newValue }
    }
    var activeTab: BrowserTab? { tabManager.activeTab }
    var activeTabBackSuccessToken: Int { tabManager.activeTabBackSuccessToken }
    var activeTabForwardSuccessToken: Int { tabManager.activeTabForwardSuccessToken }

    var canSubmitNewTab: Bool {
        !newTabQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    // MARK: - Menu actions

    func handleMenuAction(_ action: SwipeMenuAction) {
        switch action {
        case .newTab:
            presentNewTabOverlay()
        case .back:
            tabManager.triggerBackNavigationForActiveTab()
        case .forward:
            tabManager.triggerForwardNavigationForActiveTab()
        case .allTabs:
            presentAllTabsView()
        case .addBookmark, .settings:
            break
        }
    }

    func canPerformMenuAction(_ action: SwipeMenuAction) -> Bool {
        switch action {
        case .back:
            guard let tabID = activeTab?.id else { return false }
            return tabManager.canGoBack(for: tabID)
        case .forward:
            return activeTab?.canGoForward ?? false
        case .newTab, .addBookmark, .settings, .allTabs:
            return true
        }
    }

    // MARK: - Overlay management

    func presentNewTabOverlay() {
        newTabQuery = ""
        isPresentingNewTabOverlay = true
    }

    func dismissNewTabOverlay() {
        isPresentingNewTabOverlay = false
    }

    func presentAllTabsView() {
        isPresentingAllTabsView = true
    }

    func dismissAllTabsView() {
        isPresentingAllTabsView = false
    }

    // MARK: - Tab coordination

    func switchToTab(id: BrowserTab.ID) {
        tabManager.switchToTab(id: id)
        dismissAllTabsView()
    }

    func commitNewTab() {
        let trimmed = newTabQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let resolved = resolvedURL(for: trimmed) else { return }
        tabManager.openNewTab(with: resolved)
        dismissNewTabOverlay()
    }

    func openNewTab(with url: URL) {
        tabManager.openNewTab(with: url)
    }

    func closeTab(id: BrowserTab.ID) {
        let wasLastTab = tabManager.closeTab(id: id)
        if wasLastTab {
            isPresentingNewTabOverlay = true
            dismissAllTabsView()
        }
    }

    func resolvedURL(for input: String) -> URL? {
        URLResolver.resolve(input)
    }
}
