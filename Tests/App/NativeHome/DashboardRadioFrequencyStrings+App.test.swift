import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The radio frequency panel's words in the app's language: in English each is
/// the kit's own, whatever it names or counts, so nothing the pages say changes with the
/// translation's wiring.
///
/// Generated with the translation (`integrations-gen/gen.py`) from the kit's declarations.
@MainActor
struct DashboardRadioFrequencyStringsAppTests {
    private static let app = DashboardRadioFrequencyStrings.app
    private static let kit = DashboardRadioFrequencyStrings()

    // The words are read through key paths: the struct is large, and a test that copied it for
    // every word would need more stack than a test's thread has.
    private func same(_ word: KeyPath<DashboardRadioFrequencyStrings, String>, _ name: String) {
        #expect(Self.app[keyPath: word] == Self.kit[keyPath: word], "\(name)")
    }

    private func same<Value>(
        _ word: KeyPath<DashboardRadioFrequencyStrings, (Value) -> String>,
        _ value: Value,
        _ name: String
    ) {
        #expect(Self.app[keyPath: word](value) == Self.kit[keyPath: word](value), "\(name) of \(value)")
    }

    private func same<First, Second>(
        _ word: KeyPath<DashboardRadioFrequencyStrings, (First, Second) -> String>,
        _ first: First,
        _ second: Second,
        _ name: String
    ) {
        let app = Self.app[keyPath: word](first, second)
        #expect(app == Self.kit[keyPath: word](first, second), "\(name) of \(first), \(second)")
    }

    private func same<First, Second, Third>(
        _ word: KeyPath<DashboardRadioFrequencyStrings, (First, Second, Third) -> String>,
        _ values: (First, Second, Third),
        _ name: String
    ) {
        let app = Self.app[keyPath: word](values.0, values.1, values.2)
        #expect(app == Self.kit[keyPath: word](values.0, values.1, values.2), "\(name) of \(values)")
    }

    @Test func theWordsAreTheKitsInEnglish1() {
        same(\.title, "title")
        same(\.statusOnline, "statusOnline")
        same(\.statusOffline, "statusOffline")
        same(\.devicesOnlineSummary, "Alpha", "Beta", "devicesOnlineSummary")
        same(\.devicesCount, 0, "devicesCount")
        same(\.devicesCount, 1, "devicesCount")
        same(\.devicesCount, 2, "devicesCount")
        same(\.devicesCount, 7, "devicesCount")
        same(\.noDevices, "noDevices")
        same(\.loadingError, "loadingError")
        same(\.name, "name")
        same(\.type, "type")
        same(\.frequencies, "frequencies")
        same(\.lastUsed, "lastUsed")
        same(\.devicesNavigation, "devicesNavigation")
    }
}
