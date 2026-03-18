import SwiftUI

struct BrowserView: View {
    @Bindable var viewModel: BrowserViewModel
    @Bindable var leftSwipeViewModel: SwipeMenuViewModel
    @Bindable var rightSwipeViewModel: SwipeMenuViewModel
    @Namespace private var tabAnimation

    var body: some View {
        ZStack {
            if viewModel.isPresentingAllTabsView {
                AllTabsOverlayView(
                    viewModel: viewModel,
                    animationNamespace: tabAnimation
                )
            } else {
                activeTabContent
            }

            if viewModel.isPresentingNewTabOverlay {
                NewTabOverlayView(viewModel: viewModel)
                    .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .animation(.snappy(duration: 0.35), value: viewModel.isPresentingAllTabsView)
        .animation(.easeInOut(duration: 0.2), value: viewModel.isPresentingNewTabOverlay)
    }

    @ViewBuilder
    private var activeTabContent: some View {
        if let activeTab = viewModel.activeTab {
            let tabID = activeTab.id
            let tabManager = viewModel.tabManager

            BrowserWebView(
                url: tabManager.urlBinding(for: tabID),
                title: tabManager.titleBinding(for: tabID),
                canGoBack: tabManager.canGoBackBinding(for: tabID),
                canGoForward: tabManager.canGoForwardBinding(for: tabID),
                navigationCommand: tabManager.pendingNavigationCommand(for: tabID),
                onNavigationCommandHandled: { commandID in
                    tabManager.didHandleNavigationCommand(for: tabID, commandID: commandID)
                },
                onBackNavigationCompleted: {
                    tabManager.didCompleteBackNavigation(for: tabID)
                },
                onForwardNavigationCompleted: {
                    tabManager.didCompleteForwardNavigation(for: tabID)
                },
                onSnapshotCaptured: { image in
                    tabManager.updateThumbnail(image, for: tabID)
                },
                onNavigationError: { errorMessage in
                    if let errorMessage {
                        tabManager.setNavigationError(errorMessage, for: tabID)
                    } else {
                        tabManager.clearNavigationError(for: tabID)
                    }
                },
                onTargetBlankNavigation: { url in
                    tabManager.openNewTab(with: url, openerTabID: tabID)
                },
                isScrollEnabled: !leftSwipeViewModel.isEdgeSwiping && !rightSwipeViewModel.isEdgeSwiping
            )
            .id(tabID)
            .matchedGeometryEffect(id: tabID, in: tabAnimation)
            .overlay(alignment: .top) {
                if let errorMessage = activeTab.lastNavigationError {
                    BrowserErrorBannerView(message: errorMessage) {
                        tabManager.clearNavigationError(for: tabID)
                    }
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .animation(.easeInOut, value: activeTab.lastNavigationError)
        }
    }
}
