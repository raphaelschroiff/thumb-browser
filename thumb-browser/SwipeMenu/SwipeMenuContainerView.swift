import SwiftUI

struct SwipeMenuContainerView: View {
    @Bindable var viewModel: SwipeMenuViewModel
    @Bindable var browserViewModel: BrowserViewModel

    var body: some View {
        ZStack(alignment: .leading) {
            SwipeMenuView(
                viewModel: viewModel,
                isActionEnabled: browserViewModel.canPerformMenuAction,
                backSuccessToken: browserViewModel.activeTabBackSuccessToken,
                onActionSelected: handleSelectedAction
            )
            BrowserView(viewModel: browserViewModel, swipeViewModel: viewModel)
                .offset(x: viewModel.menuOffset)
                .shadow(
                    color: Color.black.opacity(0.25 * viewModel.menuProgress),
                    radius: SwipeMenuLayout.contentShadowRadius,
                    x: SwipeMenuLayout.contentShadowX,
                    y: 0
                )
        }
        .coordinateSpace(.named("swipeMenuContainer"))
        .contentShape(.rect)
        .simultaneousGesture(
            DragGesture(minimumDistance: 10, coordinateSpace: .named("swipeMenuContainer"))
                .onChanged { value in
                    viewModel.beginDrag(startLocation: value.startLocation)
                    viewModel.updateDrag(translation: value.translation, location: value.location)
                }
                .onEnded { value in
                    if let action = viewModel.endDrag(
                        location: value.location,
                        isActionEnabled: browserViewModel.canPerformMenuAction
                    ) {
                        handleSelectedAction(action)
                    }
                }
        )
        .overlay(alignment: .topLeading) {
            // Mirrored tooltip above the user's finger, rendered on top of all content
            if let hoveredID = viewModel.hoveredItemID,
               let hoveredItem = viewModel.items.first(where: { $0.id == hoveredID }),
               browserViewModel.canPerformMenuAction(hoveredItem.action) {
                SwipeMenuRowView(
                    item: hoveredItem,
                    isHovered: false,
                    isEnabled: true,
                    backSuccessToken: 0
                ) {}
                .font(.title3)
                .frame(width: SwipeMenuLayout.menuWidth - SwipeMenuLayout.menuHorizontalPadding * 2)
                .background(.regularMaterial, in: .rect(cornerRadius: SwipeMenuLayout.itemCornerRadius))
                .position(
                    x: SwipeMenuLayout.menuHorizontalPadding + (SwipeMenuLayout.menuWidth - SwipeMenuLayout.menuHorizontalPadding * 2) / 2,
                    y: viewModel.currentDragLocation.y - SwipeMenuLayout.mirrorOffsetAboveFinger
                )
                .transition(.scale(scale: 0.8).combined(with: .opacity))
                .allowsHitTesting(false)
                .id(hoveredID)
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.7), value: viewModel.hoveredItemID)
        .animation(viewModel.isDragging ? nil : .spring(response: 0.3, dampingFraction: 0.85), value: viewModel.menuProgress)
        .sensoryFeedback(.impact(weight: .light), trigger: browserViewModel.activeTabBackSuccessToken)
    }

    private func handleSelectedAction(_ action: SwipeMenuAction) {
        guard browserViewModel.canPerformMenuAction(action) else { return }
        withAnimation(.easeInOut(duration: 0.2)) {
            browserViewModel.handleMenuAction(action)
            viewModel.closeMenu()
        }
    }
}
