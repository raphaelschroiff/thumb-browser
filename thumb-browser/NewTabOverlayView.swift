import SwiftUI

struct NewTabOverlayView: View {
    @Bindable var viewModel: BrowserViewModel

    var body: some View {
        ZStack {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    viewModel.dismissNewTabOverlay()
                }
            } label: {
                NewTabOverlayBackgroundView()
                    .ignoresSafeArea()
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Dismiss new tab")

            VStack {
                Spacer(minLength: 0)
                NewTabAddressBarView(viewModel: viewModel)
                Spacer(minLength: 0)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .padding(.horizontal)
        }
    }
}
