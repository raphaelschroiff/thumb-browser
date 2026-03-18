import SwiftUI

struct AllTabsGridView: View {
    @Bindable var viewModel: BrowserViewModel
    var animationNamespace: Namespace.ID

    private let columns = [
        GridItem(.flexible(), spacing: SwipeMenuLayout.allTabsGridSpacing),
        GridItem(.flexible(), spacing: SwipeMenuLayout.allTabsGridSpacing)
    ]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: SwipeMenuLayout.allTabsGridSpacing) {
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
                    .containerRelativeFrame(
                        .vertical,
                        count: SwipeMenuLayout.allTabsVisibleRows,
                        spacing: SwipeMenuLayout.allTabsGridSpacing
                    )
                    .matchedGeometryEffect(
                        id: tab.id,
                        in: animationNamespace,
                        isSource: isActive
                    )
                }
            }
            .padding(SwipeMenuLayout.allTabsGridSpacing)
        }
        .scrollIndicators(.hidden)
    }
}
