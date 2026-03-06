import SwiftUI

struct AllTabsGridView: View {
    @Bindable var viewModel: BrowserViewModel
    var animationNamespace: Namespace.ID

    /// Number of visible rows without scrolling.
    private let visibleRows = 2
    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns) {
                ForEach(viewModel.tabs) { tab in
                    let isActive = tab.id == viewModel.activeTabID
                    AllTabsTabCellView(
                        tab: tab,
                        isActive: isActive,
                        onSelect: {
                            viewModel.switchToTab(id: tab.id)
                        },
                        onClose: {
                            viewModel.closeTab(id: tab.id)
                        }
                    )
                    .containerRelativeFrame(.vertical, count: visibleRows, spacing: 0)
                    .matchedGeometryEffect(
                        id: tab.id,
                        in: animationNamespace,
                        isSource: isActive
                    )
                }
            }
            .padding()
        }
        .scrollIndicators(.hidden)
    }
}
