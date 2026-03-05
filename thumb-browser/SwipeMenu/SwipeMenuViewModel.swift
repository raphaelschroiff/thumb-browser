import SwiftUI
import Observation

@MainActor
@Observable
final class SwipeMenuViewModel {
    var menuProgress: CGFloat = 0
    var hoveredItemID: SwipeMenuItem.ID?
    var hoverFeedbackToken = 0
    private(set) var currentDragLocation: CGPoint = .zero
    var isEdgeSwiping = false

    private(set) var itemFrames: [SwipeMenuItem.ID: CGRect] = [:]
    private(set) var isDragging = false
    private var dragStartOffset: CGFloat = 0
    private(set) var dragStartLocation: CGPoint = .zero

    let side: SwipeMenuSide
    let items: [SwipeMenuItem]

    init(side: SwipeMenuSide = .left, items: [SwipeMenuItem]? = nil) {
        self.side = side
        if let items {
            self.items = items
        } else {
            self.items = side == .left ? SwipeMenuItem.defaultLeftItems : SwipeMenuItem.defaultRightItems
        }
    }

    var menuOffset: CGFloat {
        switch side {
        case .left:
            return menuProgress * SwipeMenuLayout.menuWidth
        case .right:
            return -(menuProgress * SwipeMenuLayout.menuWidth)
        }
    }

    func beginDrag(startLocation: CGPoint, containerWidth: CGFloat) {
        guard !isDragging else { return }
        let canStart: Bool
        switch side {
        case .left:
            canStart = menuProgress > 0 || startLocation.x <= SwipeMenuLayout.edgeSwipeWidth
        case .right:
            canStart = menuProgress > 0 || startLocation.x >= containerWidth - SwipeMenuLayout.edgeSwipeWidth
        }
        guard canStart else { return }
        isDragging = true
        switch side {
        case .left:
            isEdgeSwiping = startLocation.x <= SwipeMenuLayout.edgeSwipeWidth
        case .right:
            isEdgeSwiping = startLocation.x >= containerWidth - SwipeMenuLayout.edgeSwipeWidth
        }
        dragStartOffset = menuProgress * SwipeMenuLayout.menuWidth
        dragStartLocation = startLocation
    }

    func updateDrag(translation: CGSize, location: CGPoint) {
        guard isDragging else { return }
        let effectiveTranslation: CGFloat
        switch side {
        case .left:
            effectiveTranslation = translation.width
        case .right:
            effectiveTranslation = -translation.width
        }
        let proposedOffset = dragStartOffset + effectiveTranslation
        let clampedOffset = min(max(proposedOffset, 0), SwipeMenuLayout.menuWidth)
        menuProgress = clampedOffset / SwipeMenuLayout.menuWidth
        currentDragLocation = location
        updateHoveredItem(for: location)
    }

    func endDrag(location: CGPoint, isActionEnabled: (SwipeMenuAction) -> Bool) -> SwipeMenuAction? {
        guard isDragging else { return nil }
        updateHoveredItem(for: location)
        isDragging = false

        defer {
            menuProgress = 0
            hoveredItemID = nil
            currentDragLocation = .zero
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

    func closeMenu() {
        menuProgress = 0
        hoveredItemID = nil
        currentDragLocation = .zero
        isDragging = false
        isEdgeSwiping = false
    }

}
