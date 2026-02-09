import SwiftUI

struct ContentView: View {
    @State private var viewModel = SwipeMenuViewModel()

    var body: some View {
        NavigationStack {
            SwipeMenuContainerView(viewModel: viewModel)
        }
    }
}

#Preview {
    ContentView()
}
