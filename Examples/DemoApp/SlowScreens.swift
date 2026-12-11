// Create a new SwiftUI iOS app called "DemoApp" inside Examples/DemoApp
// (Xcode > File > New > Project > App). Delete the template's DemoAppApp.swift
// and ContentView.swift, add this file, then add the PerfGuard package as a
// local dependency (File > Add Package Dependencies > Add Local, pick the repo root).

import SwiftUI
import PerfGuard

@main
struct PerfGuardDemoApp: App {
    init() {
        PerfGuard.start()
    }

    var body: some Scene {
        WindowGroup { HomeView() }
    }
}

struct HomeView: View {
    var body: some View {
        NavigationStack {
            List {
                NavigationLink("Slow feed (heavy parsing)", destination: SlowFeedView())
                NavigationLink("Main-thread hang", destination: HangView())
            }
            .navigationTitle("PerfGuard Demo")
            .accessibilityIdentifier("home.list")
        }
    }
}

/// Deliberately slow screen: parses a large JSON payload on load.
struct SlowFeedView: View {
    @State private var items: [String] = []

    var body: some View {
        List(items, id: \.self) { Text($0) }
            .accessibilityIdentifier("feed.list")
            .task {
                items = await PerfGuard.measure("LoadFeed") {
                    await FeedLoader.loadItems(count: 5_000)
                }
            }
    }
}

/// Deliberately blocks the main thread so the hang detector fires.
struct HangView: View {
    var body: some View {
        Button("Freeze for 1 second") {
            PerfGuard.measure("MainThreadHang") {
                Thread.sleep(forTimeInterval: 1.0)
            }
        }
        .accessibilityIdentifier("hang.button")
    }
}

enum FeedLoader {
    static func loadItems(count: Int) async -> [String] {
        let raw = (0..<count).map { #"{"id": \#($0), "title": "Item \#($0)"}"# }
        let json = "[" + raw.joined(separator: ",") + "]"
        let data = Data(json.utf8)
        let decoded = (try? JSONDecoder().decode([[String: AnyCodableValue]].self, from: data)) ?? []
        return decoded.compactMap { $0["title"]?.stringValue }
    }
}

/// Minimal helper so the demo can decode mixed JSON values.
enum AnyCodableValue: Decodable {
    case string(String), int(Int)
    var stringValue: String? { if case .string(let s) = self { return s } else { return nil } }
    init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        if let i = try? c.decode(Int.self) { self = .int(i) } else { self = .string(try c.decode(String.self)) }
    }
}
