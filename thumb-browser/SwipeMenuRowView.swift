import SwiftUI

struct SwipeMenuRowView: View {
    let item: SwipeMenuItem
    let isHovered: Bool
    let isEnabled: Bool
    let backSuccessToken: Int
    let action: () -> Void
    @State private var backIconScale: CGFloat = 1

    var body: some View {
        Button(action: action) {
            Label(item.title, systemImage: item.systemImage)
                .scaleEffect(item.action == .back ? backIconScale : 1)
                .frame(maxWidth: .infinity, alignment: .leading)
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
        .onChange(of: backSuccessToken) { _, _ in
            guard item.action == .back else { return }
            animateBackIcon()
        }
    }

    private func animateBackIcon() {
        Task { @MainActor in
            withAnimation(.easeOut(duration: 0.12)) {
                backIconScale = 1.12
            }
            try? await Task.sleep(for: .milliseconds(120))
            withAnimation(.easeIn(duration: 0.16)) {
                backIconScale = 1
            }
        }
    }
}
