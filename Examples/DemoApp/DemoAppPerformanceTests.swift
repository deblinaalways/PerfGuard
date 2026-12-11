// Add this file to a UI Testing Bundle target for DemoApp
// (Xcode > File > New > Target > UI Testing Bundle).

import XCTest

final class DemoAppPerformanceTests: XCTestCase {

    override func setUp() {
        continueAfterFailure = false
    }

    /// Cold launch time. Set a baseline in Xcode's test report after the
    /// first run; later runs fail if launch gets slower than the baseline.
    func testLaunchPerformance() {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }

    /// Time spent in the "LoadFeed" signpost interval emitted by PerfGuard.
    func testFeedLoadPerformance() {
        let app = XCUIApplication()
        app.launch()

        let feedMetric = XCTOSSignpostMetric(subsystem: "com.perfguard",
                                             category: "PerfGuard",
                                             name: "LoadFeed")
        let options = XCTMeasureOptions()
        options.iterationCount = 5

        measure(metrics: [feedMetric, XCTMemoryMetric(application: app)], options: options) {
            app.buttons["Slow feed (heavy parsing)"].tap()
            XCTAssertTrue(app.collectionViews["feed.list"].waitForExistence(timeout: 10))
            app.navigationBars.buttons.element(boundBy: 0).tap()
        }
    }
}
