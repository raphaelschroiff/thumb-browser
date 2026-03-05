import CoreGraphics
import Foundation
import Testing
@testable import thumb_browser

struct SwipeMenuViewModelTests {
    @Test func hoverUpdatesTriggerHaptics() async throws {
        let firstID = UUID()
        let secondID = UUID()
        let items = await [
            SwipeMenuItem(id: firstID, title: "New Tab", systemImage: "plus.square.on.square", action: .newTab),
            SwipeMenuItem(id: secondID, title: "Settings", systemImage: "gearshape", action: .settings)
        ]
        let viewModel = await MainActor.run { SwipeMenuViewModel(side: .left, items: items) }

        await MainActor.run {
            viewModel.updateItemFrames([
                firstID: CGRect(x: 0, y: 0, width: 200, height: 44),
                secondID: CGRect(x: 0, y: 60, width: 200, height: 44)
            ])
            viewModel.beginDrag(startLocation: CGPoint(x: 10, y: 10), containerWidth: 400)
            viewModel.updateDrag(translation: CGSize(width: 100, height: 0), location: CGPoint(x: 10, y: 10))
        }

        let hoverTokenAfterFirst = await MainActor.run { viewModel.hoverFeedbackToken }
        #expect(hoverTokenAfterFirst == 1)

        await MainActor.run {
            viewModel.updateDrag(translation: CGSize(width: 110, height: 0), location: CGPoint(x: 10, y: 70))
        }

        let hoverTokenAfterSecond = await MainActor.run { viewModel.hoverFeedbackToken }
        let hoveredAfterSecond = await MainActor.run { viewModel.hoveredItemID }
        #expect(hoverTokenAfterSecond == 2)
        #expect(hoveredAfterSecond == secondID)
    }

    @Test func endDragTriggersHoveredAction() async throws {
        let itemID = UUID()
        let item = SwipeMenuItem(id: itemID, title: "Back", systemImage: "arrow.left", action: .back)
        let viewModel = await MainActor.run { SwipeMenuViewModel(side: .left, items: [item]) }

        await MainActor.run {
            viewModel.updateItemFrames([
                itemID: CGRect(x: 0, y: 0, width: 200, height: 44)
            ])
            viewModel.beginDrag(startLocation: CGPoint(x: 10, y: 10), containerWidth: 400)
            viewModel.updateDrag(translation: CGSize(width: 120, height: 0), location: CGPoint(x: 10, y: 10))
        }

        let action = await MainActor.run {
            viewModel.endDrag(location: CGPoint(x: 10, y: 10), isActionEnabled: { _ in true })
        }
        #expect(action == .back)

        let menuProgress = await MainActor.run { viewModel.menuProgress }
        #expect(menuProgress == 0)
    }

    @Test func endDragWithoutHoverDismissesMenu() async throws {
        let viewModel = await MainActor.run { SwipeMenuViewModel(side: .left, items: []) }

        await MainActor.run {
            viewModel.beginDrag(startLocation: CGPoint(x: 10, y: 10), containerWidth: 400)
            viewModel.updateDrag(translation: CGSize(width: 120, height: 0), location: CGPoint(x: 300, y: 10))
        }

        let action = await MainActor.run {
            viewModel.endDrag(location: CGPoint(x: 300, y: 10), isActionEnabled: { _ in true })
        }
        #expect(action == nil)

        let menuProgress = await MainActor.run { viewModel.menuProgress }
        #expect(menuProgress == 0)
    }

    @Test func doubleBeginDragIsNoOp() async throws {
        let viewModel = await MainActor.run { SwipeMenuViewModel(side: .left, items: []) }

        await MainActor.run {
            viewModel.beginDrag(startLocation: CGPoint(x: 10, y: 10), containerWidth: 400)
            viewModel.beginDrag(startLocation: CGPoint(x: 50, y: 50), containerWidth: 400)
        }

        let isDragging = await MainActor.run { viewModel.isDragging }
        let dragStart = await MainActor.run { viewModel.dragStartLocation }
        #expect(isDragging == true)
        #expect(dragStart == CGPoint(x: 10, y: 10))
    }

    @Test func negativeTranslationClampsToZero() async throws {
        let viewModel = await MainActor.run { SwipeMenuViewModel(side: .left, items: []) }

        await MainActor.run {
            viewModel.beginDrag(startLocation: CGPoint(x: 10, y: 10), containerWidth: 400)
            viewModel.updateDrag(translation: CGSize(width: -100, height: 0), location: CGPoint(x: 10, y: 10))
        }

        let progress = await MainActor.run { viewModel.menuProgress }
        #expect(progress == 0)
    }

    @Test func currentDragLocationTracksFingerPosition() async throws {
        let itemID = UUID()
        let item = SwipeMenuItem(id: itemID, title: "Back", systemImage: "arrow.left", action: .back)
        let viewModel = await MainActor.run { SwipeMenuViewModel(side: .left, items: [item]) }

        await MainActor.run {
            viewModel.updateItemFrames([
                itemID: CGRect(x: 0, y: 0, width: 200, height: 44)
            ])
            viewModel.beginDrag(startLocation: CGPoint(x: 10, y: 20), containerWidth: 400)
            viewModel.updateDrag(translation: CGSize(width: 100, height: 50), location: CGPoint(x: 110, y: 70))
        }

        let dragLocation = await MainActor.run { viewModel.currentDragLocation }
        #expect(dragLocation == CGPoint(x: 110, y: 70))

        // After endDrag, currentDragLocation resets
        await MainActor.run {
            _ = viewModel.endDrag(location: CGPoint(x: 110, y: 70), isActionEnabled: { _ in true })
        }

        let resetLocation = await MainActor.run { viewModel.currentDragLocation }
        #expect(resetLocation == .zero)
    }

    @Test func endDragReturnsNilForDisabledAction() async throws {
        let itemID = UUID()
        let item = SwipeMenuItem(id: itemID, title: "Back", systemImage: "arrow.left", action: .back)
        let viewModel = await MainActor.run { SwipeMenuViewModel(side: .left, items: [item]) }

        await MainActor.run {
            viewModel.updateItemFrames([
                itemID: CGRect(x: 0, y: 0, width: 200, height: 44)
            ])
            viewModel.beginDrag(startLocation: CGPoint(x: 10, y: 10), containerWidth: 400)
            viewModel.updateDrag(translation: CGSize(width: 120, height: 0), location: CGPoint(x: 10, y: 10))
        }

        let action = await MainActor.run {
            viewModel.endDrag(location: CGPoint(x: 10, y: 10), isActionEnabled: { _ in false })
        }
        #expect(action == nil)
    }

    // MARK: - Right side tests

    @Test func rightSideBeginDragRequiresRightEdge() async throws {
        let viewModel = await MainActor.run { SwipeMenuViewModel(side: .right, items: []) }

        // Dragging from the left edge should not start
        await MainActor.run {
            viewModel.beginDrag(startLocation: CGPoint(x: 10, y: 100), containerWidth: 400)
        }
        let isDraggingAfterLeft = await MainActor.run { viewModel.isDragging }
        #expect(isDraggingAfterLeft == false)

        // Dragging from the right edge should start
        await MainActor.run {
            viewModel.beginDrag(startLocation: CGPoint(x: 390, y: 100), containerWidth: 400)
        }
        let isDraggingAfterRight = await MainActor.run { viewModel.isDragging }
        #expect(isDraggingAfterRight == true)
    }

    @Test func rightSideNegatesTranslation() async throws {
        let viewModel = await MainActor.run { SwipeMenuViewModel(side: .right, items: []) }

        await MainActor.run {
            viewModel.beginDrag(startLocation: CGPoint(x: 390, y: 100), containerWidth: 400)
            // Swiping left (negative translation) should increase progress for right side
            viewModel.updateDrag(translation: CGSize(width: -140, height: 0), location: CGPoint(x: 250, y: 100))
        }

        let progress = await MainActor.run { viewModel.menuProgress }
        #expect(progress == 0.5)

        let offset = await MainActor.run { viewModel.menuOffset }
        #expect(offset == -140)
    }

    @Test func rightSideEdgeSwipingFlag() async throws {
        let viewModel = await MainActor.run { SwipeMenuViewModel(side: .right, items: []) }

        await MainActor.run {
            viewModel.beginDrag(startLocation: CGPoint(x: 385, y: 100), containerWidth: 400)
        }

        let isEdgeSwiping = await MainActor.run { viewModel.isEdgeSwiping }
        #expect(isEdgeSwiping == true)
    }
}
