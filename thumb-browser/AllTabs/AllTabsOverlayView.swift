import SwiftUI

struct AllTabsOverlayView: View {
    @Bindable var viewModel: BrowserViewModel
    var animationNamespace: Namespace.ID

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            AllTabsGridView(
                viewModel: viewModel,
                animationNamespace: animationNamespace
            )
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color(.systemGroupedBackground))

            Button("New Tab", systemImage: "plus") {
                viewModel.dismissAllTabsView()
                viewModel.presentNewTabOverlay()
            }
            .bold()
            .buttonStyle(.borderedProminent)
            .clipShape(.capsule)
            .padding()
            .accessibilityIdentifier("AllTabs.NewTabButton")
        }
        .accessibilityIdentifier("AllTabs.Overlay")
    }
}
