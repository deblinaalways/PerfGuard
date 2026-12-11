# PerfGuard
[![CI](https://github.com/deblinaalways/PerfGuard/actions/workflows/ci.yml/badge.svg)](https://github.com/deblinaalways/PerfGuard/actions/workflows/ci.yml)
[](https://github.com/deblinaalways/PerfGuard/actions/workflows/ci.yml/badge.svg)
Catch iOS performance regressions before they ship.

PerfGuard is a small Swift package that makes app performance visible and testable:

- **Signpost measurement**: wrap any code path in `PerfGuard.measure("Name") { ... }` and see it in Instruments.
- **Hang detection**: a main-thread watchdog records hangs longer than 250 ms while the app runs.
- **MetricKit collection** (iOS): launch time, hangs, memory and diagnostics payloads saved as JSON.
- **Baselines and regression checks**: compare results with a stored baseline and flag anything slower than your tolerance.
- **CI gate**: XCTest performance tests run on every pull request.

> Status: in progress. Built in public, December 2026.

## Quick start

```swift
import PerfGuard

@main
struct MyApp: App {
    init() { PerfGuard.start() }
    var body: some Scene { WindowGroup { ContentView() } }
}

// Measure a code path
let items = await PerfGuard.measure("LoadFeed") {
    await api.fetchFeed()
}
```

## Measuring in XCTest

```swift
let metric = XCTOSSignpostMetric(subsystem: "com.perfguard",
                                 category: "PerfGuard",
                                 name: "LoadFeed")
measure(metrics: [metric]) {
    // drive the UI to the feed screen
}
```

## Checking against a baseline

```swift
let baseline = try PerformanceBaseline.load(from: baselineURL)
let regressions = BaselineComparator.regressions(current: ["loadFeedMs": 410],
                                                 baseline: baseline,
                                                 tolerance: 0.10)
// ["loadFeedMs: 350.0 -> 410.0 (+17%)"]
```

## Project layout

```
Sources/PerfGuard/      Library: signposts, hang detector, MetricKit, baselines
Tests/PerfGuardTests/   Unit tests
Examples/DemoApp/       Demo app with deliberately slow screens + UI performance tests
.github/workflows/      CI
```

## Roadmap

- [x] Signpost wrapper, hang detector, MetricKit collector, baseline comparator
- [ ] Demo app with slow screens and XCUITest performance tests
- [ ] CI job that fails a PR on performance regression
- [ ] Markdown report posted as a PR comment
- [ ] Optional trend dashboard

## License

MIT
