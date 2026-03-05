//
//  thumb_browserUITests.swift
//  thumb-browserUITests
//
//  Created by Raphael Schroiff on 09.02.26.
//

import XCTest

final class thumb_browserUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    override func tearDownWithError() throws {}

    @MainActor
    func testBackNavigationFromSwipeMenu() throws {
        let app = XCUIApplication()
        app.launch()

        let addressField = app.textFields["NewTab.AddressField"]
        XCTAssertTrue(addressField.waitForExistence(timeout: 5))

        addressField.tap()
        addressField.typeText("https://example.com")
        app.buttons["NewTab.GoButton"].tap()

        let webView = app.webViews["Browser.WebView"]
        XCTAssertTrue(webView.waitForExistence(timeout: 10))
        XCTAssertTrue(waitForExampleDomain(in: app) || waitForWebViewURLMarker("example.com", in: webView))

        // Back button should be disabled on the first page (no history)
        let backButton = app.buttons["SwipeMenu.back"]
        XCTAssertTrue(backButton.waitForExistence(timeout: 5))
        XCTAssertFalse(backButton.isEnabled)

        // Navigate to a second page
        let goSecondLink = app.links["More information..."]
        if goSecondLink.waitForExistence(timeout: 5) {
            goSecondLink.tap()
        } else {
            let fallbackLink = app.links.element(boundBy: 0)
            XCTAssertTrue(fallbackLink.waitForExistence(timeout: 5))
            fallbackLink.tap()
        }

        XCTAssertTrue(waitForWebViewURLMarker("iana.org", in: webView))

        // Back button should now be enabled
        XCTAssertTrue(backButton.isEnabled)

        // Swipe to select the back action from the menu
        swipeToSelectMenuItem(dy: 0.5, in: app)

        XCTAssertTrue(
            waitForExampleDomain(in: app) || waitForWebViewURLMarker("example.com", in: webView),
            "Expected to navigate back to example.com"
        )

        // Back button should be disabled again after going back
        XCTAssertFalse(backButton.isEnabled)
    }

    @MainActor
    func testLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }

    // MARK: - Helpers

    /// Swipes from the left edge into the menu to select an item.
    /// The back button is the anchor item, positioned at the drag start Y.
    /// Pass dy matching the normalized Y start to land on Back.
    private func swipeToSelectMenuItem(dy: CGFloat, in app: XCUIApplication) {
        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.01, dy: dy))
        let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.35, dy: dy))
        start.press(forDuration: 0.1, thenDragTo: end, withVelocity: .slow, thenHoldForDuration: 0.1)
    }

    private func waitForWebViewURLMarker(_ marker: String, in webView: XCUIElement) -> Bool {
        let predicate = NSPredicate(format: "value CONTAINS %@", marker)
        let expectation = XCTNSPredicateExpectation(predicate: predicate, object: webView)
        let result = XCTWaiter.wait(for: [expectation], timeout: 10)
        return result == .completed
    }

    private func waitForExampleDomain(in app: XCUIApplication) -> Bool {
        app.staticTexts["Example Domain"].waitForExistence(timeout: 10)
    }
}
