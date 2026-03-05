import SwiftUI

struct SwipeMenuView: View {
    @Bindable var viewModel: SwipeMenuViewModel
    let side: SwipeMenuSide
    let containerWidth: CGFloat
    let isActionEnabled: (SwipeMenuAction) -> Bool
    let navigationSuccessToken: Int
    let onActionSelected: (SwipeMenuAction) -> Void

    private var anchorAction: SwipeMenuAction {
        side == .left ? .back : .forward
    }

    var body: some View {
        ZStack(alignment: side == .left ? .topLeading : .topTrailing) {
            ForEach(viewModel.items) { item in
                SwipeMenuRowView(
                    item: item,
                    isHovered: viewModel.hoveredItemID == item.id,
                    isEnabled: isActionEnabled(item.action),
                    side: side,
                    navigationSuccessToken: item.action == anchorAction ? navigationSuccessToken : 0
                ) {
                    onActionSelected(item.action)
                }
                .frame(width: SwipeMenuLayout.menuWidth - SwipeMenuLayout.menuHorizontalPadding * 2)
                .background(
                    GeometryReader { proxy in
                        Color.clear.preference(
                            key: SwipeMenuItemFramePreferenceKey.self,
                            value: [item.id: proxy.frame(in: .named("swipeMenuContainer"))]
                        )
                    }
                )
                .position(
                    x: itemXPosition(),
                    y: itemYPosition(for: item, viewModel: viewModel)
                )
            }

        }
        .frame(width: SwipeMenuLayout.menuWidth)
        .frame(maxHeight: .infinity, alignment: side == .left ? .topLeading : .topTrailing)
        .background {
            Rectangle()
                .fill(.ultraThinMaterial)
                .ignoresSafeArea()
        }
        .sensoryFeedback(.impact, trigger: viewModel.hoverFeedbackToken)
        .onPreferenceChange(SwipeMenuItemFramePreferenceKey.self) { newValue in
            viewModel.updateItemFrames(newValue)
        }
    }

    private func itemXPosition() -> CGFloat {
        let itemWidth = SwipeMenuLayout.menuWidth - SwipeMenuLayout.menuHorizontalPadding * 2
        switch side {
        case .left:
            return SwipeMenuLayout.menuHorizontalPadding + itemWidth / 2
        case .right:
            return SwipeMenuLayout.menuWidth - SwipeMenuLayout.menuHorizontalPadding - itemWidth / 2
        }
    }

    private func itemYPosition(for item: SwipeMenuItem, viewModel: SwipeMenuViewModel) -> CGFloat {
        let stride = SwipeMenuLayout.itemHeight + SwipeMenuLayout.menuItemSpacing
        let anchorIndex = viewModel.items.firstIndex(where: { $0.action == anchorAction }) ?? 0
        let itemIndex = viewModel.items.firstIndex(where: { $0.id == item.id }) ?? 0
        let baseY = viewModel.dragStartLocation.y
        let offset = CGFloat(itemIndex - anchorIndex) * stride
        return baseY + offset
    }
}
