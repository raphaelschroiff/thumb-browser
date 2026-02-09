import SwiftUI

struct BrowserHomeView: View {
    @Bindable var viewModel: SwipeMenuViewModel

    var body: some View {
        VStack {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(.tint)
            Text("Thumb Browser")
                .font(.title)
                .bold()
            Text("Last action: \(viewModel.lastActionDescription)")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(.background)
    }
}
