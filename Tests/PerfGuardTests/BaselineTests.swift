import XCTest
@testable import PerfGuard

final class BaselineTests: XCTestCase {

    func testNoRegressionWithinTolerance() {
        let baseline = PerformanceBaseline(metrics: ["loadFeedMs": 300])
        let result = BaselineComparator.regressions(current: ["loadFeedMs": 320],
                                                    baseline: baseline,
                                                    tolerance: 0.10)
        XCTAssertTrue(result.isEmpty)
    }

    func testRegressionBeyondTolerance() {
        let baseline = PerformanceBaseline(metrics: ["loadFeedMs": 300])
        let result = BaselineComparator.regressions(current: ["loadFeedMs": 400],
                                                    baseline: baseline,
                                                    tolerance: 0.10)
        XCTAssertEqual(result.count, 1)
        XCTAssertEqual(result.first?.metric, "loadFeedMs")
        XCTAssertEqual(result.first?.change ?? 0, 1.0 / 3.0, accuracy: 0.001)
    }

    func testUnknownMetricsAreIgnored() {
        let baseline = PerformanceBaseline(metrics: [:])
        let result = BaselineComparator.regressions(current: ["newMetric": 999],
                                                    baseline: baseline)
        XCTAssertTrue(result.isEmpty)
    }

    func testBaselineRoundTrip() throws {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("baseline-\(UUID().uuidString).json")
        let baseline = PerformanceBaseline(metrics: ["coldLaunchMs": 900])
        try baseline.save(to: url)
        XCTAssertEqual(try PerformanceBaseline.load(from: url), baseline)
    }
}

final class HangDetectorTests: XCTestCase {

    func testDetectsBlockedMainThread() {
        let detector = HangDetector(threshold: 0.1, pollInterval: 0.01)
        detector.start()
        defer { detector.stop() }

        // Let the watchdog start, then block the main thread for 300 ms.
        RunLoop.main.run(until: Date().addingTimeInterval(0.05))
        Thread.sleep(forTimeInterval: 0.3)
        RunLoop.main.run(until: Date().addingTimeInterval(0.1))

        XCTAssertFalse(detector.events.isEmpty)
        XCTAssertGreaterThanOrEqual(detector.events.first?.duration ?? 0, 0.1)
    }
}
