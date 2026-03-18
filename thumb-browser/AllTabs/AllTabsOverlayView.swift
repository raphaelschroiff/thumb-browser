import SwiftUI

struct AllTabsOverlayView: View {
    @Bindable var viewModel: BrowserViewModel
    var animationNamespace: Namespace.ID

    var body: some View {
        VStack {
            AllTabsGridView(
                viewModel: viewModel,
                animationNamespace: animationNamespace
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            Button("New Tab", systemImage: "plus") {
                viewModel.dismissAllTabsView()
                viewModel.presentNewTabOverlay()
            }
            .bold()
            .buttonStyle(.borderedProminent)
            .clipShape(.capsule)
            .padding(.bottom, SwipeMenuLayout.allTabsNewTabButtonBottomPadding)
            .accessibilityIdentifier("AllTabs.NewTabButton")
        }
        .background(Color(.systemGroupedBackground))
        .accessibilityIdentifier("AllTabs.Overlay")
    }
}
