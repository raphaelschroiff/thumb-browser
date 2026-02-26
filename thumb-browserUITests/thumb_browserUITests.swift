//
//  thumb_browserUITests.swift
//  thumb-browserUITests
//
//  Created by Raphael Schroiff on 09.02.26.
//

import XCTest

final class thumb_browserUITests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.

        // In UI tests it is usually best to stop immediately when a failure occurs.
        continueAfterFailure = false

        // In UI tests it’s important to set the initial state - such as interface orientation - required for your tests before they run. The setUp method is a good place to do this.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    @MainActor
    func testBackNavigationFromSwipeMenu() throws {
        let app = XCUIApplication()
        app.launch()

        let addressField = app.textFields["NewTab.AddressField"]
        XCTAssertTrue(addressField.waitForExistence(timeout: 5))

        let firstURL = "https://example.com"

        addressField.tap()
        addressField.typeText(firstURL)
        app.buttons["NewTab.GoButton"].tap()

        let webView = app.webViews["Browser.WebView"]
        XCTAssertTrue(webView.waitForExistence(timeout: 10))
        XCTAssertTrue(waitForExampleDomain(in: app) || waitForWebViewURLMarker("example.com", in: webView))

        openSwipeMenu(in: app, webView: webView)
        let backButton = app.buttons["SwipeMenu.back"]
        XCTAssertTrue(backButton.waitForExistence(timeout: 5))
        XCTAssertFalse(backButton.isEnabled)
        closeSwipeMenu(in: app, webView: webView)

        let goSecondLink = app.links["More information..."]
        if goSecondLink.waitForExistence(timeout: 5) {
            goSecondLink.tap()
        } else {
            let fallbackLink = app.links.element(boundBy: 0)
            XCTAssertTrue(fallbackLink.waitForExistence(timeout: 5))
            fallbackLink.tap()
        }

        XCTAssertTrue(waitForWebViewURLMarker("iana.org", in: webView))

        openSwipeMenu(in: app, webView: webView)
        XCTAssertTrue(backButton.isEnabled)
        backButton.tap()

        if !(waitForExampleDomain(in: app) || waitForWebViewURLMarker("example.com", in: webView)) {
            openSwipeMenu(in: app, webView: webView)
            XCTAssertTrue(backButton.isEnabled)
            backButton.tap()
            XCTAssertTrue(waitForExampleDomain(in: app) || waitForWebViewURLMarker("example.com", in: webView))
        }

        openSwipeMenu(in: app, webView: webView)
        XCTAssertFalse(backButton.isEnabled)
    }

    @MainActor
    func testLaunchPerformance() throws {
        // This measures how long it takes to launch your application.
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }

    private func openSwipeMenu(in app: XCUIApplication, webView: XCUIElement) {
        for _ in 0..<3 {
            let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.01, dy: 0.5))
            let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.75, dy: 0.5))
            start.press(forDuration: 0.05, thenDragTo: end)
            if app.buttons["SwipeMenu.back"].waitForExistence(timeout: 1) {
                return
            }
        }

        XCTFail("Swipe menu failed to open")
    }

    private func closeSwipeMenu(in app: XCUIApplication, webView: XCUIElement) {
        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.8, dy: 0.5))
        let end = app.coordinate(withNormalizedOffset: CGVector(dx: 0.05, dy: 0.5))
        start.press(forDuration: 0.05, thenDragTo: end)
        _ = app.buttons["SwipeMenu.back"].waitForExistence(timeout: 0.5)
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
