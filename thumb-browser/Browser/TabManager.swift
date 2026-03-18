import Foundation
import Observation
import SwiftUI
import UIKit

@MainActor
@Observable
final class TabManager {
    var tabs: [BrowserTab]
    var activeTabID: BrowserTab.ID

    var persistenceService: TabPersistenceService?
    private var saveTask: Task<Void, Never>?

    init(initialTabs: [BrowserTab]? = nil, activeTabID: UUID? = nil) {
        let startingTabs: [BrowserTab]
        if let initialTabs, !initialTabs.isEmpty {
            startingTabs = initialTabs
        } else {
            startingTabs = [BrowserTab.blankTab]
        }
        tabs = startingTabs

        if let activeTabID, startingTabs.contains(where: { $0.id == activeTabID }) {
            self.activeTabID = activeTabID
        } else {
            self.activeTabID = startingTabs[0].id
        }
    }

    // MARK: - Persistence

    private func scheduleSave() {
        saveTask?.cancel()
        saveTask = Task {
            try? await Task.sleep(for: .seconds(1))
            guard !Task.isCancelled else { return }
            persistenceService?.save(tabs: tabs, activeTabID: activeTabID)
        }
    }

    // MARK: - Computed properties

    var activeTab: BrowserTab? {
        tabs.first(where: { $0.id == activeTabID })
    }

    var activeTabBackSuccessToken: Int {
        activeTab?.backSuccessToken ?? 0
    }

    var activeTabForwardSuccessToken: Int {
        activeTab?.forwardSuccessToken ?? 0
    }

    // MARK: - Tab CRUD

    @discardableResult
    func openNewTab(with url: URL) -> BrowserTab {
        let tab = BrowserTab(url: url)
        tabs.append(tab)
        activeTabID = tab.id
        scheduleSave()
        return tab
    }

    /// Opens a new tab for a target="_blank" navigation, inserted after the opener tab.
    @discardableResult
    func openNewTab(with url: URL, openerTabID: BrowserTab.ID) -> BrowserTab {
        let tab = BrowserTab(url: url, openerTabID: openerTabID)
        if let openerIndex = tabs.firstIndex(where: { $0.id == openerTabID }) {
            tabs.insert(tab, at: openerIndex + 1)
        } else {
            tabs.append(tab)
        }
        activeTabID = tab.id
        scheduleSave()
        return tab
    }

    /// Closes the tab with the given ID. Returns `true` if it was the last tab
    /// and a new blank tab was created.
    @discardableResult
    func closeTab(id: BrowserTab.ID) -> Bool {
        guard let index = tabs.firstIndex(where: { $0.id == id }) else { return false }

        let wasActive = (id == activeTabID)
        tabs.remove(at: index)

        if tabs.isEmpty {
            let newTab = BrowserTab.blankTab
            tabs.append(newTab)
            activeTabID = newTab.id
            scheduleSave()
            return true
        } else if wasActive {
            let newIndex = min(index, tabs.count - 1)
            activeTabID = tabs[newIndex].id
        }
        scheduleSave()
        return false
    }

    func switchToTab(id: BrowserTab.ID) {
        guard tabs.contains(where: { $0.id == id }) else { return }
        activeTabID = id
        scheduleSave()
    }

    // MARK: - Navigation commands

    func triggerBackNavigationForActiveTab() {
        guard let index = tabs.firstIndex(where: { $0.id == activeTabID }) else { return }

        // If the web view can't go back but the tab has an opener, switch to the opener tab.
        if !tabs[index].canGoBack, let openerID = tabs[index].openerTabID,
           tabs.contains(where: { $0.id == openerID }) {
            activeTabID = openerID
            scheduleSave()
            return
        }

        guard tabs[index].canGoBack else { return }

        tabs[index].navigationCommandSequence += 1
        tabs[index].pendingNavigationCommand = BrowserNavigationCommand(
            id: tabs[index].navigationCommandSequence,
            action: .goBack
        )
    }

    func triggerForwardNavigationForActiveTab() {
        guard let index = tabs.firstIndex(where: { $0.id == activeTabID }) else { return }
        guard tabs[index].canGoForward else { return }

        tabs[index].navigationCommandSequence += 1
        tabs[index].pendingNavigationCommand = BrowserNavigationCommand(
            id: tabs[index].navigationCommandSequence,
            action: .goForward
        )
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

    // MARK: - Tab properties

    func updateCanGoBack(_ canGoBack: Bool, for tabID: BrowserTab.ID) {
        guard let index = tabs.firstIndex(where: { $0.id == tabID }) else { return }
        tabs[index].canGoBack = canGoBack
    }

    func updateCanGoForward(_ canGoForward: Bool, for tabID: BrowserTab.ID) {
        guard let index = tabs.firstIndex(where: { $0.id == tabID }) else { return }
        tabs[index].canGoForward = canGoForward
    }

    func updateThumbnail(_ image: UIImage, for tabID: BrowserTab.ID) {
        guard let index = tabs.firstIndex(where: { $0.id == tabID }) else { return }
        tabs[index].thumbnail = image
    }

    func canGoBack(for tabID: BrowserTab.ID) -> Bool {
        guard let tab = tabs.first(where: { $0.id == tabID }) else { return false }
        if tab.canGoBack { return true }
        // A tab with a live opener can always "go back" to the opener.
        if let openerID = tab.openerTabID, tabs.contains(where: { $0.id == openerID }) {
            return true
        }
        return false
    }

    func canGoForward(for tabID: BrowserTab.ID) -> Bool {
        tabs.first(where: { $0.id == tabID })?.canGoForward ?? false
    }

    // MARK: - Error handling

    func setNavigationError(_ message: String, for tabID: BrowserTab.ID) {
        guard let index = tabs.firstIndex(where: { $0.id == tabID }) else { return }
        tabs[index].lastNavigationError = message
    }

    func clearNavigationError(for tabID: BrowserTab.ID) {
        guard let index = tabs.firstIndex(where: { $0.id == tabID }) else { return }
        tabs[index].lastNavigationError = nil
    }

    // MARK: - Binding factories

    func urlBinding(for tabID: BrowserTab.ID) -> Binding<URL> {
        Binding(
            get: {
                self.tabs.first(where: { $0.id == tabID })?.url ?? BrowserTab.blankURL
            },
            set: { newURL in
                guard let index = self.tabs.firstIndex(where: { $0.id == tabID }) else { return }
                self.tabs[index].url = newURL
                self.scheduleSave()
            }
        )
    }

    func titleBinding(for tabID: BrowserTab.ID) -> Binding<String> {
        Binding(
            get: {
                self.tabs.first(where: { $0.id == tabID })?.title ?? ""
            },
            set: { newTitle in
                guard let index = self.tabs.firstIndex(where: { $0.id == tabID }) else { return }
                self.tabs[index].title = newTitle
                self.scheduleSave()
            }
        )
    }

    func canGoBackBinding(for tabID: BrowserTab.ID) -> Binding<Bool> {
        Binding(
            get: {
                self.canGoBack(for: tabID)
            },
            set: { newValue in
                self.updateCanGoBack(newValue, for: tabID)
            }
        )
    }

    func canGoForwardBinding(for tabID: BrowserTab.ID) -> Binding<Bool> {
        Binding(
            get: {
                self.canGoForward(for: tabID)
            },
            set: { newValue in
                self.updateCanGoForward(newValue, for: tabID)
            }
        )
    }
}
