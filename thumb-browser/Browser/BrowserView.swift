import SwiftUI

struct BrowserView: View {
    @Bindable var viewModel: BrowserViewModel
    @Bindable var leftSwipeViewModel: SwipeMenuViewModel
    @Bindable var rightSwipeViewModel: SwipeMenuViewModel

    var body: some View {
        ZStack {
            if let activeTab = viewModel.activeTab {
                let activeTabID = activeTab.id
                let activeTabURLBinding = Binding(
                    get: {
                        viewModel.tabs.first(where: { $0.id == activeTabID })?.url ?? activeTab.url
                    },
                    set: { newURL in
                        guard let tabIndex = viewModel.tabs.firstIndex(where: { $0.id == activeTabID }) else {
                            return
                        }
                        viewModel.tabs[tabIndex].url = newURL
                    }
                )
                let activeTabCanGoBackBinding = Binding(
                    get: {
                        viewModel.canGoBack(for: activeTabID)
                    },
                    set: { newValue in
                        viewModel.updateCanGoBack(newValue, for: activeTabID)
                    }
                )
                let activeTabCanGoForwardBinding = Binding(
                    get: {
                        viewModel.canGoForward(for: activeTabID)
                    },
                    set: { newValue in
                        viewModel.updateCanGoForward(newValue, for: activeTabID)
                    }
                )
                BrowserWebView(
                    url: activeTabURLBinding,
                    canGoBack: activeTabCanGoBackBinding,
                    canGoForward: activeTabCanGoForwardBinding,
                    navigationCommand: viewModel.pendingNavigationCommand(for: activeTabID),
                    onNavigationCommandHandled: { commandID in
                        viewModel.didHandleNavigationCommand(for: activeTabID, commandID: commandID)
                    },
                    onBackNavigationCompleted: {
                        viewModel.didCompleteBackNavigation(for: activeTabID)
                    },
                    onForwardNavigationCompleted: {
                        viewModel.didCompleteForwardNavigation(for: activeTabID)
                    },
                    isScrollEnabled: !leftSwipeViewModel.isEdgeSwiping && !rightSwipeViewModel.isEdgeSwiping
                )
                .id(activeTabID)
            }

            if viewModel.isPresentingNewTabOverlay {
                NewTabOverlayView(viewModel: viewModel)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .animation(.easeInOut(duration: 0.2), value: viewModel.isPresentingNewTabOverlay)
    }
}
