import SwiftUI

struct SwipeMenuContainerView: View {
    @Bindable var viewModel: SwipeMenuViewModel
    @Bindable var browserViewModel: BrowserViewModel

    var body: some View {
        ZStack(alignment: .leading) {
            SwipeMenuView(viewModel: viewModel)
            BrowserView(viewModel: browserViewModel, swipeViewModel: viewModel)
                .offset(x: viewModel.menuOffset)
                .shadow(
                    color: Color.black.opacity(0.25 * viewModel.menuProgress),
                    radius: SwipeMenuLayout.contentShadowRadius,
                    x: SwipeMenuLayout.contentShadowX,
                    y: 0
                )
        }
        .contentShape(.rect)
        .simultaneousGesture(
            DragGesture(minimumDistance: 10, coordinateSpace: .global)
                .onChanged { value in
                    viewModel.beginDrag(startLocation: value.startLocation)
                    viewModel.updateDrag(translation: value.translation, location: value.location)
                }
                .onEnded { value in
                    if let action = viewModel.endDrag(location: value.location) {
                        viewModel.handle(action: action)
                        withAnimation(.easeInOut(duration: 0.2)) {
                           browserViewModel.handleMenuAction(action)
                       }
                    }
                }
        )
        .animation(viewModel.isDragging ? nil : .spring(response: 0.3, dampingFraction: 0.85), value: viewModel.menuProgress)
    }
}
