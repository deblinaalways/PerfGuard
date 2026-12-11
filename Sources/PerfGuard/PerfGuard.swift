import Foundation

/// Entry point for PerfGuard.
///
/// Call `PerfGuard.start()` once at app launch. Then wrap the code paths you
/// care about with `PerfGuard.measure` so they show up in Instruments and in
/// XCTest performance tests (via `XCTOSSignpostMetric`).
public enum PerfGuard {

    /// Subsystem used for all signposts. XCTest's `XCTOSSignpostMetric`
    /// must use the same subsystem and category to read them.
    public static let subsystem = "com.perfguard"
    public static let category = "PerfGuard"

    private static var hangDetector: HangDetector?

    #if canImport(MetricKit) && os(iOS)
    private static var metricCollector: MetricKitCollector?
    #endif

    /// Starts hang detection and, on iOS, MetricKit collection.
    /// - Parameter hangThreshold: how long the main thread may be blocked
    ///   before it counts as a hang. Apple treats 250 ms as a noticeable hang.
    public static func start(hangThreshold: TimeInterval = 0.25) {
        let detector = HangDetector(threshold: hangThreshold)
        detector.start()
        hangDetector = detector

        #if canImport(MetricKit) && os(iOS)
        let collector = MetricKitCollector()
        collector.start()
        metricCollector = collector
        #endif
    }

    /// Stops all collection. Useful in tests.
    public static func stop() {
        hangDetector?.stop()
        hangDetector = nil
    }

    /// Hangs recorded since `start()`.
    public static var recordedHangs: [HangEvent] {
        hangDetector?.events ?? []
    }

    /// Measures a synchronous block as a signpost interval.
    @discardableResult
    public static func measure<T>(_ name: StaticString, _ work: () throws -> T) rethrows -> T {
        let interval = Signposts.begin(name)
        defer { Signposts.end(interval) }
        return try work()
    }

    /// Measures an async block as a signpost interval.
    @discardableResult
    public static func measure<T>(_ name: StaticString, _ work: () async throws -> T) async rethrows -> T {
        let interval = Signposts.begin(name)
        defer { Signposts.end(interval) }
        return try await work()
    }

    /// Emits a single point-in-time event, for example "first frame rendered".
    public static func mark(_ name: StaticString) {
        Signposts.event(name)
    }
}
