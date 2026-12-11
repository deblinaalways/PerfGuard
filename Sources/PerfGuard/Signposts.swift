import Foundation
import os

/// Thin wrapper around `OSSignposter`.
///
/// Intervals appear in Instruments (Points of Interest / os_signpost) and can
/// be measured from XCTest with:
///
///     XCTOSSignpostMetric(subsystem: PerfGuard.subsystem,
///                         category: PerfGuard.category,
///                         name: "LoadFeed")
enum Signposts {

    static let signposter = OSSignposter(subsystem: PerfGuard.subsystem,
                                         category: PerfGuard.category)

    struct Interval {
        let name: StaticString
        let state: OSSignpostIntervalState
    }

    static func begin(_ name: StaticString) -> Interval {
        let id = signposter.makeSignpostID()
        let state = signposter.beginInterval(name, id: id)
        return Interval(name: name, state: state)
    }

    static func end(_ interval: Interval) {
        signposter.endInterval(interval.name, interval.state)
    }

    static func event(_ name: StaticString) {
        signposter.emitEvent(name)
    }
}
