import SwiftUI

struct SwipeMenuRowView: View {
    let item: SwipeMenuItem
    let isHovered: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(item.title, systemImage: item.systemImage)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, SwipeMenuLayout.itemVerticalPadding)
                .padding(.horizontal, SwipeMenuLayout.itemHorizontalPadding)
                .background(isHovered ? Color.primary.opacity(0.12) : Color.clear)
                .clipShape(.rect(cornerRadius: SwipeMenuLayout.itemCornerRadius))
        }
        .buttonStyle(.plain)
        .frame(height: SwipeMenuLayout.itemHeight)
    }
}
