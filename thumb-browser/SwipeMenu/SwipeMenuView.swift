import SwiftUI

struct SwipeMenuView: View {
    @Bindable var viewModel: SwipeMenuViewModel
    let isActionEnabled: (SwipeMenuAction) -> Bool
    let backSuccessToken: Int
    let onActionSelected: (SwipeMenuAction) -> Void

    var body: some View {
        ZStack(alignment: .topLeading) {
            ForEach(viewModel.items) { item in
                SwipeMenuRowView(
                    item: item,
                    isHovered: viewModel.hoveredItemID == item.id,
                    isEnabled: isActionEnabled(item.action),
                    backSuccessToken: item.action == .back ? backSuccessToken : 0
                ) {
                    onActionSelected(item.action)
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
                    y: itemYPosition(for: item, viewModel: viewModel)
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

    private func itemYPosition(for item: SwipeMenuItem, viewModel: SwipeMenuViewModel) -> CGFloat {
        let stride = SwipeMenuLayout.itemHeight + SwipeMenuLayout.menuItemSpacing
        let backIndex = viewModel.items.firstIndex(where: { $0.action == .back }) ?? 0
        let itemIndex = viewModel.items.firstIndex(where: { $0.id == item.id }) ?? 0
        let baseY = viewModel.isDragging
            ? viewModel.dragStartLocation.y
            : SwipeMenuLayout.menuVerticalPadding + (CGFloat(backIndex) * stride) + SwipeMenuLayout.itemHeight / 2
        let offset = CGFloat(itemIndex - backIndex) * stride
        return baseY + offset
    }
}
