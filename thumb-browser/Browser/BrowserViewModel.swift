import Foundation
import Observation
import SwiftUI
import UIKit

@MainActor
@Observable
final class BrowserViewModel {
    var tabs: [BrowserTab]
    var activeTabID: BrowserTab.ID
    var isPresentingNewTabOverlay = false
    var isPresentingAllTabsView = false
    var newTabQuery = ""

    init(initialTabs: [BrowserTab]? = nil) {
        let startingTabs: [BrowserTab]
        if let initialTabs, !initialTabs.isEmpty {
            startingTabs = initialTabs
        } else {
            startingTabs = [BrowserTab.blankTab]
            isPresentingNewTabOverlay = true
        }
        tabs = startingTabs
        activeTabID = startingTabs[0].id
    }

    var activeTab: BrowserTab? {
        tabs.first(where: { $0.id == activeTabID })
    }

    var canSubmitNewTab: Bool {
        !newTabQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var activeTabBackSuccessToken: Int {
        activeTab?.backSuccessToken ?? 0
    }

    var activeTabForwardSuccessToken: Int {
        activeTab?.forwardSuccessToken ?? 0
    }

    func handleMenuAction(_ action: SwipeMenuAction) {
        switch action {
        case .newTab:
            presentNewTabOverlay()
        case .back:
            triggerBackNavigationForActiveTab()
        case .forward:
            triggerForwardNavigationForActiveTab()
        case .allTabs:
            presentAllTabsView()
        case .addBookmark, .settings:
            break
        }
    }

    func canPerformMenuAction(_ action: SwipeMenuAction) -> Bool {
        switch action {
        case .back:
            return activeTab?.canGoBack ?? false
        case .forward:
            return activeTab?.canGoForward ?? false
        case .newTab, .addBookmark, .settings, .allTabs:
            return true
        }
    }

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

    func switchToTab(id: BrowserTab.ID) {
        guard tabs.contains(where: { $0.id == id }) else { return }
        activeTabID = id
        dismissAllTabsView()
    }

    func commitNewTab() {
        let trimmed = newTabQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let resolved = resolvedURL(for: trimmed) else {
            return
        }
        openNewTab(with: resolved)
        dismissNewTabOverlay()
    }

    func openNewTab(with url: URL) {
        let tab = BrowserTab(url: url)
        tabs.append(tab)
        activeTabID = tab.id
    }

    func closeTab(id: BrowserTab.ID) {
        guard let index = tabs.firstIndex(where: { $0.id == id }) else { return }

        let wasActive = (id == activeTabID)
        tabs.remove(at: index)

        if tabs.isEmpty {
            let newTab = BrowserTab.blankTab
            tabs.append(newTab)
            activeTabID = newTab.id
            isPresentingNewTabOverlay = true
            dismissAllTabsView()
        } else if wasActive {
            let newIndex = min(index, tabs.count - 1)
            activeTabID = tabs[newIndex].id
        }
    }

    func updateThumbnail(_ image: UIImage, for tabID: BrowserTab.ID) {
        guard let index = tabs.firstIndex(where: { $0.id == tabID }) else { return }
        tabs[index].thumbnail = image
    }

    func canGoBack(for tabID: BrowserTab.ID) -> Bool {
        tabs.first(where: { $0.id == tabID })?.canGoBack ?? false
    }

    func updateCanGoBack(_ canGoBack: Bool, for tabID: BrowserTab.ID) {
        guard let index = tabs.firstIndex(where: { $0.id == tabID }) else { return }
        tabs[index].canGoBack = canGoBack
    }

    func canGoForward(for tabID: BrowserTab.ID) -> Bool {
        tabs.first(where: { $0.id == tabID })?.canGoForward ?? false
    }

    func updateCanGoForward(_ canGoForward: Bool, for tabID: BrowserTab.ID) {
        guard let index = tabs.firstIndex(where: { $0.id == tabID }) else { return }
        tabs[index].canGoForward = canGoForward
    }

    func pendingNavigationCommand(for tabID: BrowserTab.ID) -> BrowserNavigationCommand? {
        tabs.first(where: { $0.id == tabID })?.pendingNavigationCommand
    }

    func didHandleNavigationCommand(for tabID: BrowserTab.ID, commandID: Int) {
        guard let index = tabs.firstIndex(where: { $0.id == tabID }) else { return }
        guard tabs[index].pendingNavigationCommand?.id == commandID else { return }
        tabs[index].pendingNavigationCommand = nil
    }

    func didCompleteBackNavigation(for tabID: BrowserTab.ID) {
        guard let index = tabs.firstIndex(where: { $0.id == tabID }) else { return }
        tabs[index].backSuccessToken += 1
    }

    func didCompleteForwardNavigation(for tabID: BrowserTab.ID) {
        guard let index = tabs.firstIndex(where: { $0.id == tabID }) else { return }
        tabs[index].forwardSuccessToken += 1
    }

    func resolvedURL(for input: String) -> URL? {
        URLResolver.resolve(input)
    }

    private func triggerBackNavigationForActiveTab() {
        guard let index = tabs.firstIndex(where: { $0.id == activeTabID }) else { return }
        guard tabs[index].canGoBack else { return }

        tabs[index].navigationCommandSequence += 1
        tabs[index].pendingNavigationCommand = BrowserNavigationCommand(
            id: tabs[index].navigationCommandSequence,
            action: .goBack
        )
    }

    private func triggerForwardNavigationForActiveTab() {
        guard let index = tabs.firstIndex(where: { $0.id == activeTabID }) else { return }
        guard tabs[index].canGoForward else { return }

        tabs[index].navigationCommandSequence += 1
        tabs[index].pendingNavigationCommand = BrowserNavigationCommand(
            id: tabs[index].navigationCommandSequence,
            action: .goForward
        )
    }
}
