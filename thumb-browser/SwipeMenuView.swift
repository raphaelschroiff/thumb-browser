import SwiftUI

struct SwipeMenuView: View {
    @Bindable var viewModel: SwipeMenuViewModel

    var body: some View {
        ZStack(alignment: .topLeading) {
            ForEach(viewModel.items) { item in
                SwipeMenuRowView(item: item, isHovered: viewModel.hoveredItemID == item.id) {
                    viewModel.handle(action: item.action)
                }
                .frame(width: SwipeMenuLayout.menuWidth - SwipeMenuLayout.menuHorizontalPadding * 2)
                .background(
                    GeometryReader { proxy in
                        Color.clear.preference(
                            key: SwipeMenuItemFramePreferenceKey.self,
                            value: [item.id: proxy.frame(in: .global)]
                        )
                    }
                )
                .position(
                    x: SwipeMenuLayout.menuHorizontalPadding + (SwipeMenuLayout.menuWidth - SwipeMenuLayout.menuHorizontalPadding * 2) / 2,
                    y: viewModel.itemYPosition(for: item)
                )
            }
        }
        .frame(width: SwipeMenuLayout.menuWidth)
        .frame(maxHeight: .infinity, alignment: .topLeading)
        .background(.ultraThinMaterial)
        .ignoresSafeArea()
        .sensoryFeedback(.impact, trigger: viewModel.hoverFeedbackToken)
        .onPreferenceChange(SwipeMenuItemFramePreferenceKey.self) { newValue in
            viewModel.updateItemFrames(newValue)
        }
    }
}
