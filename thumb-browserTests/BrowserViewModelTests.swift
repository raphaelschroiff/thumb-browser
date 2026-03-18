import Foundation
import Testing
@testable import thumb_browser

struct BrowserViewModelTests {
    @Test func resolvesFullyQualifiedURL() async throws {
        let viewModel = await MainActor.run { BrowserViewModel() }
        let resolved = await MainActor.run {
            viewModel.resolvedURL(for: "https://apple.com")
        }
        #expect(resolved?.absoluteString == "https://apple.com")
    }

    @Test func resolvesLikelyURLByAddingScheme() async throws {
        let viewModel = await MainActor.run { BrowserViewModel() }
        let resolved = await MainActor.run {
            viewModel.resolvedURL(for: "example.com")
        }
        #expect(resolved?.absoluteString == "https://example.com")
    }

    @Test func resolvesSearchQueryToGoogleURL() async throws {
        let viewModel = await MainActor.run { BrowserViewModel() }
        let resolved = await MainActor.run {
            viewModel.resolvedURL(for: "swift ui")
        }
        let components = resolved.flatMap { URLComponents(url: $0, resolvingAgainstBaseURL: false) }
        #expect(components?.host == "www.google.com")
        #expect(components?.path == "/search")
        #expect(components?.queryItems?.first(where: { $0.name == "q" })?.value == "swift ui")
    }

    @Test func commitNewTabUpdatesActiveTab() async throws {
        let viewModel = await MainActor.run { BrowserViewModel() }

        await MainActor.run {
            viewModel.newTabQuery = "apple.com"
            viewModel.commitNewTab()
        }

        let activeTabURL = await MainActor.run {
            viewModel.activeTab?.url.absoluteString
        }
        let tabsCount = await MainActor.run { viewModel.tabs.count }
        #expect(activeTabURL == "https://apple.com")
        #expect(tabsCount == 2)
    }

    @Test func backActionRequiresHistory() async throws {
        let viewModel = await MainActor.run { BrowserViewModel() }
        let activeTabID = await MainActor.run { viewModel.activeTabID }

        let canGoBackBefore = await MainActor.run {
            viewModel.canPerformMenuAction(.back)
        }
        #expect(canGoBackBefore == false)

        await MainActor.run {
            viewModel.tabManager.updateCanGoBack(true, for: activeTabID)
        }
        let canGoBackAfter = await MainActor.run {
            viewModel.canPerformMenuAction(.back)
        }
        #expect(canGoBackAfter == true)
    }

    @Test func backActionQueuesNavigationCommand() async throws {
        let viewModel = await MainActor.run { BrowserViewModel() }
        let activeTabID = await MainActor.run { viewModel.activeTabID }

        await MainActor.run {
            viewModel.tabManager.updateCanGoBack(true, for: activeTabID)
            viewModel.handleMenuAction(.back)
        }

        let command = await MainActor.run {
            viewModel.tabManager.pendingNavigationCommand(for: activeTabID)
        }
        #expect(command?.action == .goBack)
        #expect(command?.id == 1)
    }

    @Test func closeTabRemovesFromTabs() async throws {
        let viewModel = await MainActor.run { BrowserViewModel() }

        await MainActor.run {
            viewModel.newTabQuery = "apple.com"
            viewModel.commitNewTab()
        }

        let tabsCountBefore = await MainActor.run { viewModel.tabs.count }
        #expect(tabsCountBefore == 2)

        let firstTabID = await MainActor.run { viewModel.tabs[0].id }
        await MainActor.run {
            viewModel.closeTab(id: firstTabID)
        }

        let tabsCountAfter = await MainActor.run { viewModel.tabs.count }
        #expect(tabsCountAfter == 1)
    }

    @Test func forwardActionRequiresHistory() async throws {
        let viewModel = await MainActor.run { BrowserViewModel() }
        let activeTabID = await MainActor.run { viewModel.activeTabID }

        let canGoForwardBefore = await MainActor.run {
            viewModel.canPerformMenuAction(.forward)
        }
        #expect(canGoForwardBefore == false)

        await MainActor.run {
            viewModel.tabManager.updateCanGoForward(true, for: activeTabID)
        }
        let canGoForwardAfter = await MainActor.run {
            viewModel.canPerformMenuAction(.forward)
        }
        #expect(canGoForwardAfter == true)
    }

    @Test func forwardActionQueuesNavigationCommand() async throws {
        let viewModel = await MainActor.run { BrowserViewModel() }
        let activeTabID = await MainActor.run { viewModel.activeTabID }

        await MainActor.run {
            viewModel.tabManager.updateCanGoForward(true, for: activeTabID)
            viewModel.handleMenuAction(.forward)
        }

        let command = await MainActor.run {
            viewModel.tabManager.pendingNavigationCommand(for: activeTabID)
        }
        #expect(command?.action == .goForward)
        #expect(command?.id == 1)
    }

    @Test func forwardSuccessTokenIncrements() async throws {
        let viewModel = await MainActor.run { BrowserViewModel() }
        let activeTabID = await MainActor.run { viewModel.activeTabID }

        let tokenBefore = await MainActor.run { viewModel.activeTabForwardSuccessToken }
        #expect(tokenBefore == 0)

        await MainActor.run {
            viewModel.tabManager.didCompleteForwardNavigation(for: activeTabID)
        }

        let tokenAfter = await MainActor.run { viewModel.activeTabForwardSuccessToken }
        #expect(tokenAfter == 1)
    }

    @Test func canGoBackReadsFromTabDirectly() async throws {
        let viewModel = await MainActor.run { BrowserViewModel() }
        let activeTabID = await MainActor.run { viewModel.activeTabID }

        let canGoBackBefore = await MainActor.run {
            viewModel.tabManager.canGoBack(for: activeTabID)
        }
        #expect(canGoBackBefore == false)

        await MainActor.run {
            viewModel.tabManager.updateCanGoBack(true, for: activeTabID)
        }

        let canGoBackAfter = await MainActor.run {
            viewModel.tabManager.canGoBack(for: activeTabID)
        }
        #expect(canGoBackAfter == true)

        let tabCanGoBack = await MainActor.run {
            viewModel.tabs.first(where: { $0.id == activeTabID })?.canGoBack
        }
        #expect(tabCanGoBack == true)
    }

    @Test func presentAndDismissAllTabsView() async throws {
        let viewModel = await MainActor.run { BrowserViewModel() }

        let initialState = await MainActor.run { viewModel.isPresentingAllTabsView }
        #expect(initialState == false)

        await MainActor.run { viewModel.presentAllTabsView() }
        let presented = await MainActor.run { viewModel.isPresentingAllTabsView }
        #expect(presented == true)

        await MainActor.run { viewModel.dismissAllTabsView() }
        let dismissed = await MainActor.run { viewModel.isPresentingAllTabsView }
        #expect(dismissed == false)
    }

    @Test func switchToTabChangesActiveTab() async throws {
        let viewModel = await MainActor.run { BrowserViewModel() }

        await MainActor.run {
            viewModel.openNewTab(with: URL(string: "https://apple.com")!)
            viewModel.presentAllTabsView()
        }

        let firstTabID = await MainActor.run { viewModel.tabs[0].id }
        await MainActor.run { viewModel.switchToTab(id: firstTabID) }

        let activeID = await MainActor.run { viewModel.activeTabID }
        let allTabsDismissed = await MainActor.run { viewModel.isPresentingAllTabsView }
        #expect(activeID == firstTabID)
        #expect(allTabsDismissed == false)
    }

    @Test func closeActiveTabSwitchesToNearestTab() async throws {
        let viewModel = await MainActor.run { BrowserViewModel() }

        await MainActor.run {
            viewModel.openNewTab(with: URL(string: "https://apple.com")!)
            viewModel.openNewTab(with: URL(string: "https://google.com")!)
        }

        let tabsCount = await MainActor.run { viewModel.tabs.count }
        #expect(tabsCount == 3)

        let secondTabID = await MainActor.run { viewModel.tabs[1].id }
        await MainActor.run {
            viewModel.activeTabID = secondTabID
            viewModel.closeTab(id: secondTabID)
        }

        let newActiveID = await MainActor.run { viewModel.activeTabID }
        let remainingCount = await MainActor.run { viewModel.tabs.count }
        #expect(remainingCount == 2)
        let lastTabID = await MainActor.run { viewModel.tabs[1].id }
        #expect(newActiveID == lastTabID)
    }

    @Test func closeLastTabCreatesBlankTab() async throws {
        let viewModel = await MainActor.run { BrowserViewModel() }
        let onlyTabID = await MainActor.run { viewModel.tabs[0].id }

        await MainActor.run { viewModel.closeTab(id: onlyTabID) }

        let tabsCount = await MainActor.run { viewModel.tabs.count }
        let newTabOverlay = await MainActor.run { viewModel.isPresentingNewTabOverlay }
        let activeURL = await MainActor.run { viewModel.activeTab?.url }
        #expect(tabsCount == 1)
        #expect(newTabOverlay == true)
        #expect(activeURL == BrowserTab.blankURL)
    }

    @Test func allTabsMenuActionPresentsOverlay() async throws {
        let viewModel = await MainActor.run { BrowserViewModel() }

        await MainActor.run { viewModel.handleMenuAction(.allTabs) }

        let presented = await MainActor.run { viewModel.isPresentingAllTabsView }
        #expect(presented == true)
    }

    @Test func canPerformBackActionWithOpenerTab() async throws {
        let viewModel = await MainActor.run { BrowserViewModel() }
        let openerID = await MainActor.run { viewModel.activeTabID }

        await MainActor.run {
            viewModel.tabManager.openNewTab(
                with: URL(string: "https://new.com")!,
                openerTabID: openerID
            )
        }

        // The new tab can't go back in web view, but has an opener
        let canGoBack = await MainActor.run { viewModel.canPerformMenuAction(.back) }
        #expect(canGoBack == true)
    }

    @Test func backActionOnOpenerTabSwitchesToOpener() async throws {
        let viewModel = await MainActor.run { BrowserViewModel() }
        let openerID = await MainActor.run { viewModel.activeTabID }

        await MainActor.run {
            viewModel.tabManager.openNewTab(
                with: URL(string: "https://new.com")!,
                openerTabID: openerID
            )
            viewModel.handleMenuAction(.back)
        }

        let activeID = await MainActor.run { viewModel.activeTabID }
        #expect(activeID == openerID)
    }

    @Test func canPerformAllTabsAction() async throws {
        let viewModel = await MainActor.run { BrowserViewModel() }

        let canPerform = await MainActor.run { viewModel.canPerformMenuAction(.allTabs) }
        #expect(canPerform == true)
    }
}
