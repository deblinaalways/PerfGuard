import Foundation

/// A main-thread hang that lasted longer than the configured threshold.
public struct HangEvent: Codable, Equatable, Sendable {
    public let date: Date
    public let duration: TimeInterval
}

/// Watchdog that pings the main queue from a background thread and records
/// any period where the main thread did not respond within `threshold`.
///
/// This is a lightweight, in-app complement to MetricKit's hang diagnostics,
/// which only arrive in daily payloads.
final class HangDetector: @unchecked Sendable {

    private let threshold: TimeInterval
    private let pollInterval: TimeInterval
    private let queue = DispatchQueue(label: "com.perfguard.hangdetector", qos: .utility)
    private let lock = NSLock()
    private var _events: [HangEvent] = []
    private var running = false

    init(threshold: TimeInterval, pollInterval: TimeInterval = 0.05) {
        self.threshold = threshold
        self.pollInterval = pollInterval
    }

    var events: [HangEvent] {
        lock.lock(); defer { lock.unlock() }
        return _events
    }

    func start() {
        lock.lock()
        guard !running else { lock.unlock(); return }
        running = true
        lock.unlock()
        queue.async { [weak self] in self?.loop() }
    }

    func stop() {
        lock.lock(); running = false; lock.unlock()
    }

    private var isRunning: Bool {
        lock.lock(); defer { lock.unlock() }
        return running
    }

    private func loop() {
        while isRunning {
            let semaphore = DispatchSemaphore(value: 0)
            let sent = Date()
            DispatchQueue.main.async { semaphore.signal() }

            if semaphore.wait(timeout: .now() + threshold) == .timedOut {
                // Main thread is blocked: wait until it responds to get the full duration.
                semaphore.wait()
                let duration = Date().timeIntervalSince(sent)
                record(HangEvent(date: sent, duration: duration))
            }
            Thread.sleep(forTimeInterval: pollInterval)
        }
    }

    private func record(_ event: HangEvent) {
        lock.lock(); _events.append(event); lock.unlock()
    }
}
