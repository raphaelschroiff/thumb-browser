import SwiftUI

struct ContentView: View {
    @State private var leftViewModel = SwipeMenuViewModel(side: .left)
    @State private var rightViewModel = SwipeMenuViewModel(side: .right)
    @State private var browserViewModel = BrowserViewModel()

    var body: some View {
        NavigationStack {
            SwipeMenuContainerView(
                leftViewModel: leftViewModel,
                rightViewModel: rightViewModel,
                browserViewModel: browserViewModel
            )
        }
    }
}

#Preview {
    ContentView()
}
