import Foundation

/// A stored set of expected performance numbers, for example
/// `["coldLaunchMs": 900, "loadFeedMs": 350]`.
public struct PerformanceBaseline: Codable, Equatable, Sendable {
    public var metrics: [String: Double]

    public init(metrics: [String: Double]) {
        self.metrics = metrics
    }

    public static func load(from url: URL) throws -> PerformanceBaseline {
        try JSONDecoder().decode(PerformanceBaseline.self, from: Data(contentsOf: url))
    }

    public func save(to url: URL) throws {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try encoder.encode(self).write(to: url)
    }
}

/// One metric that got worse than its baseline by more than the tolerance.
public struct Regression: Equatable, Sendable, CustomStringConvertible {
    public let metric: String
    public let baseline: Double
    public let current: Double

    /// Relative change, for example 0.25 means 25% slower.
    public var change: Double { (current - baseline) / baseline }

    public var description: String {
        String(format: "%@: %.1f -> %.1f (+%.0f%%)", metric, baseline, current, change * 100)
    }
}

public enum BaselineComparator {

    /// Compares current results with a baseline. Lower values are treated as
    /// better (times, memory). Metrics missing from the baseline are ignored.
    /// - Parameter tolerance: allowed slowdown, 0.10 means 10%.
    public static func regressions(current: [String: Double],
                                   baseline: PerformanceBaseline,
                                   tolerance: Double = 0.10) -> [Regression] {
        current.compactMap { name, value in
            guard let expected = baseline.metrics[name], expected > 0 else { return nil }
            return value > expected * (1 + tolerance)
                ? Regression(metric: name, baseline: expected, current: value)
                : nil
        }
        .sorted { $0.metric < $1.metric }
    }
}
