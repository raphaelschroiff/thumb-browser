import SwiftUI

struct SwipeMenuContainerView: View {
    @Bindable var leftViewModel: SwipeMenuViewModel
    @Bindable var rightViewModel: SwipeMenuViewModel
    @Bindable var browserViewModel: BrowserViewModel

    var body: some View {
        GeometryReader { geometry in
            let containerWidth = geometry.size.width

            ZStack {
                // Left menu (leading edge) — only visible while active
                if leftViewModel.menuProgress > 0 {
                    SwipeMenuView(
                        viewModel: leftViewModel,
                        side: .left,
                        containerWidth: containerWidth,
                        isActionEnabled: browserViewModel.canPerformMenuAction,
                        navigationSuccessToken: browserViewModel.activeTabBackSuccessToken,
                        onActionSelected: { handleSelectedAction($0, from: leftViewModel) }
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                }

                // Right menu (trailing edge) — only visible while active
                if rightViewModel.menuProgress > 0 {
                    SwipeMenuView(
                        viewModel: rightViewModel,
                        side: .right,
                        containerWidth: containerWidth,
                        isActionEnabled: browserViewModel.canPerformMenuAction,
                        navigationSuccessToken: browserViewModel.activeTabForwardSuccessToken,
                        onActionSelected: { handleSelectedAction($0, from: rightViewModel) }
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .trailing)
                }

                // Browser content
                BrowserView(
                    viewModel: browserViewModel,
                    leftSwipeViewModel: leftViewModel,
                    rightSwipeViewModel: rightViewModel
                )
                .offset(x: leftViewModel.menuOffset + rightViewModel.menuOffset)
                .shadow(
                    color: Color.black.opacity(0.25 * leftViewModel.menuProgress),
                    radius: SwipeMenuLayout.contentShadowRadius,
                    x: SwipeMenuLayout.contentShadowX,
                    y: 0
                )
                .shadow(
                    color: Color.black.opacity(0.25 * rightViewModel.menuProgress),
                    radius: SwipeMenuLayout.contentShadowRadius,
                    x: SwipeMenuLayout.contentShadowXRight,
                    y: 0
                )
            }
            .coordinateSpace(.named("swipeMenuContainer"))
            .contentShape(.rect)
            .simultaneousGesture(
                DragGesture(minimumDistance: 10, coordinateSpace: .named("swipeMenuContainer"))
                    .onChanged { value in
                        dispatchDragChanged(value: value, containerWidth: containerWidth)
                    }
                    .onEnded { value in
                        dispatchDragEnded(value: value)
                    }
            )
            .overlay(alignment: .topLeading) {
                tooltipOverlay(for: leftViewModel, side: .left, containerWidth: containerWidth)
            }
            .overlay(alignment: .topTrailing) {
                tooltipOverlay(for: rightViewModel, side: .right, containerWidth: containerWidth)
            }
            .animation(.spring(response: 0.35, dampingFraction: 0.7), value: leftViewModel.hoveredItemID)
            .animation(.spring(response: 0.35, dampingFraction: 0.7), value: rightViewModel.hoveredItemID)
            .animation(leftViewModel.isDragging ? nil : .spring(response: 0.3, dampingFraction: 0.85), value: leftViewModel.menuProgress)
            .animation(rightViewModel.isDragging ? nil : .spring(response: 0.3, dampingFraction: 0.85), value: rightViewModel.menuProgress)
            .sensoryFeedback(.impact(weight: .light), trigger: browserViewModel.activeTabBackSuccessToken)
            .sensoryFeedback(.impact(weight: .light), trigger: browserViewModel.activeTabForwardSuccessToken)
        }
    }

    @ViewBuilder
    private func tooltipOverlay(for viewModel: SwipeMenuViewModel, side: SwipeMenuSide, containerWidth: CGFloat) -> some View {
        if let hoveredID = viewModel.hoveredItemID,
           let hoveredItem = viewModel.items.first(where: { $0.id == hoveredID }),
           browserViewModel.canPerformMenuAction(hoveredItem.action) {
            let tooltipWidth = SwipeMenuLayout.menuWidth - SwipeMenuLayout.menuHorizontalPadding * 2
            SwipeMenuRowView(
                item: hoveredItem,
                isHovered: false,
                isEnabled: true,
                side: side,
                navigationSuccessToken: 0
            ) {}
            .font(.title3)
            .frame(width: tooltipWidth)
            .background(.regularMaterial, in: .rect(cornerRadius: SwipeMenuLayout.itemCornerRadius))
            .position(
                x: tooltipXPosition(for: side, tooltipWidth: tooltipWidth, containerWidth: containerWidth),
                y: viewModel.currentDragLocation.y - SwipeMenuLayout.mirrorOffsetAboveFinger
            )
            .transition(.scale(scale: 0.8).combined(with: .opacity))
            .allowsHitTesting(false)
            .id(hoveredID)
        }
    }

    private func tooltipXPosition(for side: SwipeMenuSide, tooltipWidth: CGFloat, containerWidth: CGFloat) -> CGFloat {
        switch side {
        case .left:
            return SwipeMenuLayout.menuHorizontalPadding + tooltipWidth / 2
        case .right:
            return containerWidth - SwipeMenuLayout.menuHorizontalPadding - tooltipWidth / 2
        }
    }

    private func dispatchDragChanged(value: DragGesture.Value, containerWidth: CGFloat) {
        // Only one menu can be active at a time
        if !leftViewModel.isDragging && !rightViewModel.isDragging {
            // Neither is dragging — try to start one
            leftViewModel.beginDrag(startLocation: value.startLocation, containerWidth: containerWidth)
            if !leftViewModel.isDragging {
                rightViewModel.beginDrag(startLocation: value.startLocation, containerWidth: containerWidth)
            }
        }

        if leftViewModel.isDragging {
            leftViewModel.updateDrag(translation: value.translation, location: value.location)
        } else if rightViewModel.isDragging {
            rightViewModel.updateDrag(translation: value.translation, location: value.location)
        }
    }

    private func dispatchDragEnded(value: DragGesture.Value) {
        if leftViewModel.isDragging {
            if let action = leftViewModel.endDrag(
                location: value.location,
                isActionEnabled: browserViewModel.canPerformMenuAction
            ) {
                handleSelectedAction(action, from: leftViewModel)
            }
        } else if rightViewModel.isDragging {
            if let action = rightViewModel.endDrag(
                location: value.location,
                isActionEnabled: browserViewModel.canPerformMenuAction
            ) {
                handleSelectedAction(action, from: rightViewModel)
            }
        }
    }

    private func handleSelectedAction(_ action: SwipeMenuAction, from viewModel: SwipeMenuViewModel) {
        guard browserViewModel.canPerformMenuAction(action) else { return }
        withAnimation(.easeInOut(duration: 0.2)) {
            browserViewModel.handleMenuAction(action)
            viewModel.closeMenu()
        }
    }
}
