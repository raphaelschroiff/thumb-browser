import SwiftUI

struct ContentView: View {
    @State private var viewModel = SwipeMenuViewModel()
    @State private var browserViewModel = BrowserViewModel()

    var body: some View {
        NavigationStack {
            SwipeMenuContainerView(viewModel: viewModel, browserViewModel: browserViewModel)
        }
    }
}

#Preview {
    ContentView()
}
