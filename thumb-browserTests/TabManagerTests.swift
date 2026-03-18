import Foundation
import Testing
@testable import thumb_browser

struct TabManagerTests {
    @Test func initialStateHasOneBlankTab() async throws {
        let manager = await MainActor.run { TabManager() }

        let tabsCount = await MainActor.run { manager.tabs.count }
        let activeTab = await MainActor.run { manager.activeTab }
        #expect(tabsCount == 1)
        #expect(activeTab?.url == BrowserTab.blankURL)
    }

    @Test func initialStateWithCustomTabs() async throws {
        let tabs = [
            BrowserTab(url: URL(string: "https://apple.com")!),
            BrowserTab(url: URL(string: "https://google.com")!)
        ]
        let manager = await MainActor.run { TabManager(initialTabs: tabs) }

        let tabsCount = await MainActor.run { manager.tabs.count }
        let activeTabURL = await MainActor.run { manager.activeTab?.url.absoluteString }
        #expect(tabsCount == 2)
        #expect(activeTabURL == "https://apple.com")
    }

    @Test func openNewTabAppendsAndActivates() async throws {
        let manager = await MainActor.run { TabManager() }

        await MainActor.run {
            manager.openNewTab(with: URL(string: "https://apple.com")!)
        }

        let tabsCount = await MainActor.run { manager.tabs.count }
        let activeTabURL = await MainActor.run { manager.activeTab?.url.absoluteString }
        #expect(tabsCount == 2)
        #expect(activeTabURL == "https://apple.com")
    }

    @Test func closeTabRemovesTab() async throws {
        let manager = await MainActor.run { TabManager() }

        await MainActor.run {
            manager.openNewTab(with: URL(string: "https://apple.com")!)
        }

        let firstTabID = await MainActor.run { manager.tabs[0].id }
        await MainActor.run { manager.closeTab(id: firstTabID) }

        let tabsCount = await MainActor.run { manager.tabs.count }
        #expect(tabsCount == 1)
    }

    @Test func closeLastTabCreatesBlankTab() async throws {
        let manager = await MainActor.run { TabManager() }
        let onlyTabID = await MainActor.run { manager.tabs[0].id }

        let wasLast = await MainActor.run { manager.closeTab(id: onlyTabID) }

        let tabsCount = await MainActor.run { manager.tabs.count }
        let activeURL = await MainActor.run { manager.activeTab?.url }
        #expect(wasLast == true)
        #expect(tabsCount == 1)
        #expect(activeURL == BrowserTab.blankURL)
    }

    @Test func switchToTabChangesActiveTab() async throws {
        let manager = await MainActor.run { TabManager() }

        await MainActor.run {
            manager.openNewTab(with: URL(string: "https://apple.com")!)
        }

        let firstTabID = await MainActor.run { manager.tabs[0].id }
        await MainActor.run { manager.switchToTab(id: firstTabID) }

        let activeID = await MainActor.run { manager.activeTabID }
        #expect(activeID == firstTabID)
    }

    @Test func switchToInvalidTabIsIgnored() async throws {
        let manager = await MainActor.run { TabManager() }
        let originalID = await MainActor.run { manager.activeTabID }

        await MainActor.run { manager.switchToTab(id: UUID()) }

        let activeID = await MainActor.run { manager.activeTabID }
        #expect(activeID == originalID)
    }

    @Test func triggerBackNavigationCreatesCommand() async throws {
        let manager = await MainActor.run { TabManager() }
        let activeTabID = await MainActor.run { manager.activeTabID }

        await MainActor.run {
            manager.updateCanGoBack(true, for: activeTabID)
            manager.triggerBackNavigationForActiveTab()
        }

        let command = await MainActor.run { manager.pendingNavigationCommand(for: activeTabID) }
        #expect(command?.action == .goBack)
        #expect(command?.id == 1)
    }

    @Test func triggerForwardNavigationCreatesCommand() async throws {
        let manager = await MainActor.run { TabManager() }
        let activeTabID = await MainActor.run { manager.activeTabID }

        await MainActor.run {
            manager.updateCanGoForward(true, for: activeTabID)
            manager.triggerForwardNavigationForActiveTab()
        }

        let command = await MainActor.run { manager.pendingNavigationCommand(for: activeTabID) }
        #expect(command?.action == .goForward)
        #expect(command?.id == 1)
    }

    @Test func backNavigationIgnoredWhenCannotGoBack() async throws {
        let manager = await MainActor.run { TabManager() }
        let activeTabID = await MainActor.run { manager.activeTabID }

        await MainActor.run { manager.triggerBackNavigationForActiveTab() }

        let command = await MainActor.run { manager.pendingNavigationCommand(for: activeTabID) }
        #expect(command == nil)
    }

    @Test func didHandleNavigationCommandClearsPending() async throws {
        let manager = await MainActor.run { TabManager() }
        let activeTabID = await MainActor.run { manager.activeTabID }

        await MainActor.run {
            manager.updateCanGoBack(true, for: activeTabID)
            manager.triggerBackNavigationForActiveTab()
            manager.didHandleNavigationCommand(for: activeTabID, commandID: 1)
        }

        let command = await MainActor.run { manager.pendingNavigationCommand(for: activeTabID) }
        #expect(command == nil)
    }

    @Test func backSuccessTokenIncrements() async throws {
        let manager = await MainActor.run { TabManager() }
        let activeTabID = await MainActor.run { manager.activeTabID }

        let tokenBefore = await MainActor.run { manager.activeTabBackSuccessToken }
        #expect(tokenBefore == 0)

        await MainActor.run { manager.didCompleteBackNavigation(for: activeTabID) }

        let tokenAfter = await MainActor.run { manager.activeTabBackSuccessToken }
        #expect(tokenAfter == 1)
    }

    @Test func canGoBackAndForwardUpdates() async throws {
        let manager = await MainActor.run { TabManager() }
        let activeTabID = await MainActor.run { manager.activeTabID }

        let backBefore = await MainActor.run { manager.canGoBack(for: activeTabID) }
        let forwardBefore = await MainActor.run { manager.canGoForward(for: activeTabID) }
        #expect(backBefore == false)
        #expect(forwardBefore == false)

        await MainActor.run {
            manager.updateCanGoBack(true, for: activeTabID)
            manager.updateCanGoForward(true, for: activeTabID)
        }

        let backAfter = await MainActor.run { manager.canGoBack(for: activeTabID) }
        let forwardAfter = await MainActor.run { manager.canGoForward(for: activeTabID) }
        #expect(backAfter == true)
        #expect(forwardAfter == true)
    }

    // MARK: - Target blank (opener tab) tests

    @Test func openNewTabWithOpenerInsertsAfterOpener() async throws {
        let tabs = [
            BrowserTab(url: URL(string: "https://a.com")!),
            BrowserTab(url: URL(string: "https://b.com")!),
            BrowserTab(url: URL(string: "https://c.com")!)
        ]
        let manager = await MainActor.run { TabManager(initialTabs: tabs) }
        let openerID = await MainActor.run { manager.tabs[0].id }

        await MainActor.run {
            manager.openNewTab(with: URL(string: "https://new.com")!, openerTabID: openerID)
        }

        let urls = await MainActor.run { manager.tabs.map(\.url.absoluteString) }
        #expect(urls == ["https://a.com", "https://new.com", "https://b.com", "https://c.com"])
    }

    @Test func openNewTabWithOpenerSetsOpenerTabID() async throws {
        let manager = await MainActor.run { TabManager() }
        let openerID = await MainActor.run { manager.tabs[0].id }

        await MainActor.run {
            manager.openNewTab(with: URL(string: "https://new.com")!, openerTabID: openerID)
        }

        let newTab = await MainActor.run { manager.activeTab }
        #expect(newTab?.openerTabID == openerID)
    }

    @Test func openNewTabWithOpenerActivatesNewTab() async throws {
        let manager = await MainActor.run { TabManager() }
        let openerID = await MainActor.run { manager.tabs[0].id }

        await MainActor.run {
            manager.openNewTab(with: URL(string: "https://new.com")!, openerTabID: openerID)
        }

        let activeURL = await MainActor.run { manager.activeTab?.url.absoluteString }
        #expect(activeURL == "https://new.com")
    }

    @Test func canGoBackReturnsTrueForTabWithOpener() async throws {
        let manager = await MainActor.run { TabManager() }
        let openerID = await MainActor.run { manager.tabs[0].id }

        await MainActor.run {
            manager.openNewTab(with: URL(string: "https://new.com")!, openerTabID: openerID)
        }

        let newTabID = await MainActor.run { manager.activeTabID }
        let canGoBack = await MainActor.run { manager.canGoBack(for: newTabID) }
        #expect(canGoBack == true)
    }

    @Test func canGoBackReturnsFalseForTabWithClosedOpener() async throws {
        let manager = await MainActor.run { TabManager() }
        let openerID = await MainActor.run { manager.tabs[0].id }

        await MainActor.run {
            manager.openNewTab(with: URL(string: "https://new.com")!, openerTabID: openerID)
        }

        let newTabID = await MainActor.run { manager.activeTabID }
        await MainActor.run { manager.closeTab(id: openerID) }

        let canGoBack = await MainActor.run { manager.canGoBack(for: newTabID) }
        #expect(canGoBack == false)
    }

    @Test func backNavigationSwitchesToOpenerWhenWebViewCantGoBack() async throws {
        let manager = await MainActor.run { TabManager() }
        let openerID = await MainActor.run { manager.tabs[0].id }

        await MainActor.run {
            manager.openNewTab(with: URL(string: "https://new.com")!, openerTabID: openerID)
            manager.triggerBackNavigationForActiveTab()
        }

        let activeID = await MainActor.run { manager.activeTabID }
        #expect(activeID == openerID)
    }

    @Test func backNavigationUsesWebViewHistoryBeforeOpener() async throws {
        let manager = await MainActor.run { TabManager() }
        let openerID = await MainActor.run { manager.tabs[0].id }

        await MainActor.run {
            manager.openNewTab(with: URL(string: "https://new.com")!, openerTabID: openerID)
        }

        let newTabID = await MainActor.run { manager.activeTabID }

        await MainActor.run {
            // Simulate the web view reporting it can go back (user navigated within the tab)
            manager.updateCanGoBack(true, for: newTabID)
            manager.triggerBackNavigationForActiveTab()
        }

        // Should issue a navigation command, not switch to opener
        let activeID = await MainActor.run { manager.activeTabID }
        let command = await MainActor.run { manager.pendingNavigationCommand(for: newTabID) }
        #expect(activeID == newTabID)
        #expect(command?.action == .goBack)
    }

    @Test func errorSetAndClear() async throws {
        let manager = await MainActor.run { TabManager() }
        let activeTabID = await MainActor.run { manager.activeTabID }

        await MainActor.run {
            manager.setNavigationError("Page not found", for: activeTabID)
        }

        let error = await MainActor.run { manager.activeTab?.lastNavigationError }
        #expect(error == "Page not found")

        await MainActor.run {
            manager.clearNavigationError(for: activeTabID)
        }

        let clearedError = await MainActor.run { manager.activeTab?.lastNavigationError }
        #expect(clearedError == nil)
    }
}
