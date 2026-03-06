import SwiftUI

struct AllTabsTabCellView: View {
    let tab: BrowserTab
    let isActive: Bool
    let onSelect: () -> Void
    let onClose: () -> Void

    var body: some View {
        Button(action: onSelect) {
            VStack(spacing: 0) {
                thumbnailView
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipped()
                    .clipShape(.rect(cornerRadii: .init(topLeading: 12, topTrailing: 12)))

                HStack {
                    Text(displayTitle)
                        .font(.caption)
                        .bold()
                        .lineLimit(1)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Button("Close", systemImage: "xmark.circle.fill") {
                        onClose()
                    }
                    .labelStyle(.iconOnly)
                    .font(.title2)
                    .foregroundStyle(.secondary)
                    .frame(width: 40, height: 40)
                    .contentShape(.rect)
                    .accessibilityLabel("Close tab")
                }
                .frame(height: 44)
                .padding(.horizontal, 8)
            }
            .background(.regularMaterial)
            .clipShape(.rect(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(isActive ? Color.accentColor : .clear, lineWidth: 3)
            )
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("AllTabs.Cell.\(tab.id.uuidString)")
    }

    @ViewBuilder
    private var thumbnailView: some View {
        if let thumbnail = tab.thumbnail {
            Image(uiImage: thumbnail)
                .resizable()
                .scaledToFill()
        } else {
            Rectangle()
                .fill(.quaternary)
                .overlay {
                    Image(systemName: "globe")
                        .font(.title)
                        .foregroundStyle(.secondary)
                }
        }
    }

    private var displayTitle: String {
        tab.title.isEmpty ? "Untitled" : tab.title
    }
}
