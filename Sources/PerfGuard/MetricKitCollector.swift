#if canImport(MetricKit) && os(iOS)
import Foundation
import MetricKit

/// Receives MetricKit payloads (launch time, hangs, memory, CPU, diagnostics)
/// and saves their JSON to the app's Caches folder so you can inspect or
/// upload them later.
///
/// Note: MetricKit delivers payloads about once a day on real devices.
/// In Xcode you can trigger one with Debug > Simulate MetricKit Payloads.
final class MetricKitCollector: NSObject, MXMetricManagerSubscriber {

    private let folder: URL = {
        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
        let url = caches.appendingPathComponent("PerfGuard/MetricKit", isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }()

    func start() {
        MXMetricManager.shared.add(self)
    }

    func didReceive(_ payloads: [MXMetricPayload]) {
        for payload in payloads {
            save(payload.jsonRepresentation(), prefix: "metrics")
        }
    }

    func didReceive(_ payloads: [MXDiagnosticPayload]) {
        for payload in payloads {
            save(payload.jsonRepresentation(), prefix: "diagnostics")
        }
    }

    private func save(_ data: Data, prefix: String) {
        let name = "\(prefix)-\(Int(Date().timeIntervalSince1970)).json"
        try? data.write(to: folder.appendingPathComponent(name))
    }
}
#endif
