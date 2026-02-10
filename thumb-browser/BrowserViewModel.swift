import Foundation
import Observation
import SwiftUI

@MainActor
@Observable
final class BrowserViewModel {
    var tabs: [BrowserTab]
    var activeTabID: BrowserTab.ID
    var isPresentingNewTabOverlay = false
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

    func handleMenuAction(_ action: SwipeMenuAction) {
        switch action {
        case .newTab:
            presentNewTabOverlay()
        case .addBookmark, .back, .settings:
            break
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
}
