import SwiftUI
import SwiftData

struct ContentView: View {
    @State private var leftViewModel = SwipeMenuViewModel(side: .left)
    @State private var rightViewModel = SwipeMenuViewModel(side: .right)
    @State private var browserViewModel: BrowserViewModel?
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        NavigationStack {
            if let browserViewModel {
                SwipeMenuContainerView(
                    leftViewModel: leftViewModel,
                    rightViewModel: rightViewModel,
                    browserViewModel: browserViewModel
                )
            } else {
                ProgressView()
            }
        }
        .task {
            let service = TabPersistenceService(modelContext: modelContext)
            let viewModel: BrowserViewModel

            if let restored = service.loadTabs() {
                viewModel = BrowserViewModel(
                    initialTabs: restored.tabs,
                    activeTabID: restored.activeTabID
                )
            } else {
                viewModel = BrowserViewModel()
            }

            viewModel.tabManager.persistenceService = service
            browserViewModel = viewModel
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [PersistentTab.self, PersistentActiveTab.self], inMemory: true)
}
