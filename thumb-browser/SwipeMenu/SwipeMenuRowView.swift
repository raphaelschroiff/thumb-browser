import SwiftUI

struct SwipeMenuRowView: View {
    let item: SwipeMenuItem
    let isHovered: Bool
    let isEnabled: Bool
    let side: SwipeMenuSide
    let navigationSuccessToken: Int
    let action: () -> Void
    @State private var iconScale: CGFloat = 1

    private var isNavigationItem: Bool {
        item.action == .back || item.action == .forward
    }

    var body: some View {
        Button(action: action) {
            Label(item.title, systemImage: item.systemImage)
                .scaleEffect(isNavigationItem ? iconScale : 1)
                .frame(maxWidth: .infinity, alignment: side == .left ? .leading : .trailing)
                .padding(.vertical, SwipeMenuLayout.itemVerticalPadding)
                .padding(.horizontal, SwipeMenuLayout.itemHorizontalPadding)
                .background(isHovered && isEnabled ? Color.primary.opacity(0.12) : Color.clear)
                .clipShape(.rect(cornerRadius: SwipeMenuLayout.itemCornerRadius))
                .opacity(isEnabled ? 1 : 0.45)
        }
        .disabled(!isEnabled)
        .buttonStyle(.plain)
        .frame(height: SwipeMenuLayout.itemHeight)
        .accessibilityIdentifier(item.action.accessibilityIdentifier)
        .onChange(of: navigationSuccessToken) { _, _ in
            guard isNavigationItem else { return }
            animateIcon()
        }
    }

    private func animateIcon() {
        Task { @MainActor in
            withAnimation(.easeOut(duration: 0.12)) {
                iconScale = 1.12
            }
            try? await Task.sleep(for: .milliseconds(120))
            withAnimation(.easeIn(duration: 0.16)) {
                iconScale = 1
            }
        }
    }
}
