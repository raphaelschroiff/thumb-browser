import SwiftUI
import Observation

@MainActor
@Observable
final class SwipeMenuViewModel {
    var menuProgress: CGFloat = 0
    var hoveredItemID: SwipeMenuItem.ID?
    var lastActionDescription = "None"
    var hoverFeedbackToken = 0
    var isEdgeSwiping = false

    private(set) var itemFrames: [SwipeMenuItem.ID: CGRect] = [:]
    private(set) var isDragging = false
    private var dragStartOffset: CGFloat = 0
    private var dragStartLocation: CGPoint = .zero

    let items: [SwipeMenuItem]

    init(items: [SwipeMenuItem]? = nil) {
        self.items = items ?? SwipeMenuItem.defaultItems
    }

    var menuOffset: CGFloat {
        menuProgress * SwipeMenuLayout.menuWidth
    }

    func beginDrag(startLocation: CGPoint) {
        guard !isDragging else { return }
        let canStart = menuProgress > 0 || startLocation.x <= SwipeMenuLayout.edgeSwipeWidth
        guard canStart else { return }
        isDragging = true
        isEdgeSwiping = startLocation.x <= SwipeMenuLayout.edgeSwipeWidth
        dragStartOffset = menuOffset
        dragStartLocation = startLocation
    }

    func updateDrag(translation: CGSize, location: CGPoint) {
        guard isDragging else { return }
        let proposedOffset = dragStartOffset + translation.width
        let clampedOffset = min(max(proposedOffset, 0), SwipeMenuLayout.menuWidth)
        menuProgress = clampedOffset / SwipeMenuLayout.menuWidth
        updateHoveredItem(for: location)
    }

    func endDrag(location: CGPoint, isActionEnabled: (SwipeMenuAction) -> Bool) -> SwipeMenuAction? {
        guard isDragging else { return nil }
        updateHoveredItem(for: location)
        isDragging = false

        defer {
            menuProgress = 0
            hoveredItemID = nil
            isEdgeSwiping = false
        }

        guard let hoveredItemID,
              let item = items.first(where: { $0.id == hoveredItemID }) else {
            return nil
        }

        guard isActionEnabled(item.action) else {
            return nil
        }

        return item.action
    }

    func updateItemFrames(_ frames: [SwipeMenuItem.ID: CGRect]) {
        itemFrames = frames
    }

    func updateHoveredItem(for location: CGPoint) {
        guard isDragging else {
            hoveredItemID = nil
            return
        }

        let hovered = itemFrames.first(where: { $0.value.contains(location) })?.key
        if hovered != hoveredItemID, hovered != nil {
            hoverFeedbackToken += 1
        }
        hoveredItemID = hovered
    }

    func handle(action: SwipeMenuAction) {
        lastActionDescription = action.rawValue
    }

    func closeMenu() {
        menuProgress = 0
        hoveredItemID = nil
        isDragging = false
        isEdgeSwiping = false
    }

    func itemYPosition(for item: SwipeMenuItem) -> CGFloat {
        let stride = SwipeMenuLayout.itemHeight + SwipeMenuLayout.menuItemSpacing
        let backIndex = items.firstIndex(where: { $0.action == .back }) ?? 0
        let itemIndex = items.firstIndex(where: { $0.id == item.id }) ?? 0
        let baseY = isDragging
            ? dragStartLocation.y
            : SwipeMenuLayout.menuVerticalPadding + (CGFloat(backIndex) * stride) + SwipeMenuLayout.itemHeight / 2
        let offset = CGFloat(itemIndex - backIndex) * stride
        return baseY + offset
    }
}
