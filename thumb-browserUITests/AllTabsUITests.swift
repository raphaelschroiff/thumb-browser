import XCTest

final class AllTabsUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testAllTabsViewShowsAndDismisses() throws {
        let app = XCUIApplication()
        app.launch()

        // Navigate to a page first
        let addressField = app.textFields["NewTab.AddressField"]
        XCTAssertTrue(addressField.waitForExistence(timeout: 5))
        addressField.tap()
        addressField.typeText("https://example.com")
        app.buttons["NewTab.GoButton"].tap()

        let webView = app.webViews["Browser.WebView"]
        XCTAssertTrue(webView.waitForExistence(timeout: 10))

        // Wait for page to load
        XCTAssertTrue(
            waitForStaticText("Example Domain", in: app)
            || waitForWebViewURLMarker("example.com", in: webView)
        )

        // Swipe from the left edge to open the menu, targeting "All Tabs"
        // Items: New Tab (0), All Tabs (1), Add Bookmarks (2), Back (3=anchor), Settings (4)
        // Anchor (Back) is at drag start Y. All Tabs is 2 strides (120pt) above.
        // If drag starts at normalized Y=0.5 (~437pt on iPhone 17 Pro),
        // All Tabs is at ~317pt which is normalized ~0.36.
        // We drag from left edge at Y=0.5, then move to the All Tabs Y position.
        swipeToSelectAllTabs(in: app)

        // Verify the All Tabs overlay appears
        let allTabsOverlay = app.otherElements["AllTabs.Overlay"]
        XCTAssertTrue(allTabsOverlay.waitForExistence(timeout: 5), "All Tabs view should appear")

        // Verify the New Tab button is visible
        let newTabButton = app.buttons["AllTabs.NewTabButton"]
        XCTAssertTrue(newTabButton.exists, "New Tab button should be visible in All Tabs view")

        // Tap the tab cell to dismiss All Tabs and switch back to that tab
        let tabCell = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH 'AllTabs.Cell.'")).firstMatch
        XCTAssertTrue(tabCell.waitForExistence(timeout: 5), "A tab cell should exist")
        tabCell.tap()

        // Verify we're back to the browser
        XCTAssertTrue(webView.waitForExistence(timeout: 5), "Web view should reappear after selecting a tab")
    }

    @MainActor
    func testAllTabsNewTabButton() throws {
        let app = XCUIApplication()
        app.launch()

        // Navigate to a page first
        let addressField = app.textFields["NewTab.AddressField"]
        XCTAssertTrue(addressField.waitForExistence(timeout: 5))
        addressField.tap()
        addressField.typeText("https://example.com")
        app.buttons["NewTab.GoButton"].tap()

        let webView = app.webViews["Browser.WebView"]
        XCTAssertTrue(webView.waitForExistence(timeout: 10))
        XCTAssertTrue(
            waitForStaticText("Example Domain", in: app)
            || waitForWebViewURLMarker("example.com", in: webView)
        )

        // Open All Tabs
        swipeToSelectAllTabs(in: app)

        let allTabsOverlay = app.otherElements["AllTabs.Overlay"]
        XCTAssertTrue(allTabsOverlay.waitForExistence(timeout: 5))

        // Tap the New Tab button
        let newTabButton = app.buttons["AllTabs.NewTabButton"]
        XCTAssertTrue(newTabButton.exists)
        newTabButton.tap()

        // Verify the new tab address field appears
        let newAddressField = app.textFields["NewTab.AddressField"]
        XCTAssertTrue(newAddressField.waitForExistence(timeout: 5), "New tab address field should appear")
    }

    // MARK: - Helpers

    /// Swipes from the left edge to select "All Tabs" from the menu.
    /// The anchor item (Back) is at index 3, All Tabs is at index 1 (2 strides above).
    /// Stride = 60pt. We drag from left edge, then curve up to the All Tabs position.
    private func swipeToSelectAllTabs(in app: XCUIApplication) {
        let startY: CGFloat = 0.5
        // All Tabs is 2 strides (120pt) above the anchor.
        // Approximate normalized offset: 120 / 874 ≈ 0.137
        let allTabsY: CGFloat = startY - 0.137

        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.01, dy: startY))
        let mid = app.coordinate(withNormalizedOffset: CGVector(dx: 0.20, dy: startY))
        let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.35, dy: allTabsY))

        // Begin the drag from the edge, move right to open the menu, then move up to All Tabs
        start.press(forDuration: 0.05, thenDragTo: mid, withVelocity: .slow, thenHoldForDuration: 0.1)
        mid.press(forDuration: 0.05, thenDragTo: end, withVelocity: .slow, thenHoldForDuration: 0.1)
    }

    private func waitForWebViewURLMarker(_ marker: String, in webView: XCUIElement) -> Bool {
        let predicate = NSPredicate(format: "value CONTAINS %@", marker)
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: webView)
        return XCTWaiter.wait(for: [expectation], timeout: 10) == .completed
    }

    private func waitForStaticText(_ text: String, in app: XCUIApplication) -> Bool {
        app.staticTexts[text].waitForExistence(timeout: 10)
    }
}
