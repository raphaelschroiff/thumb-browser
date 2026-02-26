import Foundation
import Observation
import SwiftUI

struct BrowserNavigationCommand: Equatable {
    enum Action: Equatable {
        case goBack
    }

    let id: Int
    let action: Action
}

struct BrowserTabSessionState {
    var canGoBack = false
    var pendingNavigationCommand: BrowserNavigationCommand?
    var navigationCommandSequence = 0
    var backSuccessToken = 0
}

@MainActor
@Observable
final class BrowserViewModel {
    var tabs: [BrowserTab]
    var activeTabID: BrowserTab.ID
    var isPresentingNewTabOverlay = false
    var newTabQuery = ""
    private var tabSessionStates: [BrowserTab.ID: BrowserTabSessionState]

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
        tabSessionStates = Dictionary(
            uniqueKeysWithValues: startingTabs.map { ($0.id, BrowserTabSessionState()) }
        )
    }

    var activeTab: BrowserTab? {
        tabs.first(where: { $0.id == activeTabID })
    }

    var canSubmitNewTab: Bool {
        !newTabQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var activeTabBackSuccessToken: Int {
        guard let tabID = activeTab?.id else { return 0 }
        return tabSessionStates[tabID]?.backSuccessToken ?? 0
    }

    func handleMenuAction(_ action: SwipeMenuAction) {
        switch action {
        case .newTab:
            presentNewTabOverlay()
        case .back:
            triggerBackNavigationForActiveTab()
        case .addBookmark, .settings:
            break
        }
    }

    func canPerformMenuAction(_ action: SwipeMenuAction) -> Bool {
        switch action {
        case .back:
            guard let tabID = activeTab?.id else { return false }
            return tabSessionStates[tabID]?.canGoBack ?? false
        case .newTab, .addBookmark, .settings:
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
        tabSessionStates[tab.id] = BrowserTabSessionState()
    }

    func canGoBack(for tabID: BrowserTab.ID) -> Bool {
        tabSessionStates[tabID]?.canGoBack ?? false
    }

    func updateCanGoBack(_ canGoBack: Bool, for tabID: BrowserTab.ID) {
        var state = tabSessionStates[tabID] ?? BrowserTabSessionState()
        state.canGoBack = canGoBack
        tabSessionStates[tabID] = state
    }

    func pendingNavigationCommand(for tabID: BrowserTab.ID) -> BrowserNavigationCommand? {
        tabSessionStates[tabID]?.pendingNavigationCommand
    }

    func didHandleNavigationCommand(for tabID: BrowserTab.ID, commandID: Int) {
        guard var state = tabSessionStates[tabID] else { return }
        guard state.pendingNavigationCommand?.id == commandID else { return }
        state.pendingNavigationCommand = nil
        tabSessionStates[tabID] = state
    }

    func didCompleteBackNavigation(for tabID: BrowserTab.ID) {
        guard var state = tabSessionStates[tabID] else { return }
        state.backSuccessToken += 1
        tabSessionStates[tabID] = state
    }

    func resolvedURL(for input: String) -> URL? {
        guard !input.isEmpty else { return nil }

        if let url = URL(string: input), url.scheme != nil {
            return url
        }

        if isLikelyURL(input) {
            return URL(string: "https://\(input)")
        }

        return searchURL(for: input)
    }

    private func isLikelyURL(_ input: String) -> Bool {
        let hasSpace = input.contains(" ")
        let hasDot = input.contains(".")
        return hasDot && !hasSpace
    }

    private func searchURL(for query: String) -> URL? {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "www.google.com"
        components.path = "/search"
        components.queryItems = [
            URLQueryItem(name: "q", value: query)
        ]
        return components.url
    }

    private func triggerBackNavigationForActiveTab() {
        guard let tabID = activeTab?.id else { return }
        guard tabSessionStates[tabID]?.canGoBack ?? false else { return }

        var state = tabSessionStates[tabID] ?? BrowserTabSessionState()
        state.navigationCommandSequence += 1
        state.pendingNavigationCommand = BrowserNavigationCommand(
            id: state.navigationCommandSequence,
            action: .goBack
        )
        tabSessionStates[tabID] = state
    }
}
