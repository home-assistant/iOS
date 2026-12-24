import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The connectivity list's and the panels' shared words in the app's language: in English each is
/// the kit's own, whatever it names or counts, so nothing the pages say changes with the
/// translation's wiring.
///
/// Generated with the translation (`integrations-gen/gen.py`) from the kit's declarations.
@MainActor
struct DashboardIntegrationsStringsAppTests {
    private static let app = DashboardIntegrationsStrings.app
    private static let kit = DashboardIntegrationsStrings()

    // The words are read through key paths: the struct is large, and a test that copied it for
    // every word would need more stack than a test's thread has.
    private func same(_ word: KeyPath<DashboardIntegrationsStrings, String>, _ name: String) {
        #expect(Self.app[keyPath: word] == Self.kit[keyPath: word], "\(name)")
    }

    private func same<Value>(
        _ word: KeyPath<DashboardIntegrationsStrings, (Value) -> String>,
        _ value: Value,
        _ name: String
    ) {
        #expect(Self.app[keyPath: word](value) == Self.kit[keyPath: word](value), "\(name) of \(value)")
    }

    private func same<First, Second>(
        _ word: KeyPath<DashboardIntegrationsStrings, (First, Second) -> String>,
        _ first: First,
        _ second: Second,
        _ name: String
    ) {
        let app = Self.app[keyPath: word](first, second)
        #expect(app == Self.kit[keyPath: word](first, second), "\(name) of \(first), \(second)")
    }

    private func same<First, Second, Third>(
        _ word: KeyPath<DashboardIntegrationsStrings, (First, Second, Third) -> String>,
        _ values: (First, Second, Third),
        _ name: String
    ) {
        let app = Self.app[keyPath: word](values.0, values.1, values.2)
        #expect(app == Self.kit[keyPath: word](values.0, values.1, values.2), "\(name) of \(values)")
    }

    @Test func theWordsAreTheKitsInEnglish1() {
        same(\.connectivityTitle, "connectivityTitle")
        same(\.connectivityDescription, "connectivityDescription")
        for value in ConnectivityPage.allCases {
            same(\.pageTitle, value, "pageTitle")
        }
        for value in ConnectivityPage.allCases {
            same(\.pageDescription, value, "pageDescription")
        }
        same(\.failedToLoad, "failedToLoad")
        same(\.yes, "yes")
        same(\.no, "no")
        same(\.save, "save")
        same(\.delete, "delete")
        same(\.remove, "remove")
        same(\.refresh, "refresh")
        same(\.continueLabel, "continueLabel")
        same(\.back, "back")
        same(\.next, "next")
        same(\.done, "done")
        same(\.copy, "copy")
        same(\.unknown, "unknown")
        same(\.search, "search")
        same(\.name, "name")
        same(\.menu, "menu")
        same(\.submit, "submit")
        same(\.and, "and")
        same(\.integrationPageOpenConfigPanel, "Alpha", "integrationPageOpenConfigPanel")
        same(\.integrationPageAddDevice, "integrationPageAddDevice")
        same(\.configFlowMissingTitle, "Alpha", "configFlowMissingTitle")
        same(\.configFlowMissingZwaveZigbee, ("Alpha", "Beta", "Gamma"), "configFlowMissingZwaveZigbee")
        same(\.configFlowMissingMatter, ("Alpha", "Beta", "Gamma"), "configFlowMissingMatter")
        same(\.configFlowSupportedHardware, "configFlowSupportedHardware")
        same(\.configFlowProceed, "configFlowProceed")
    }

    /// The words are held by reference and read once: every page drawn asks for them.
    @Test func theWordsAreReadOnce() {
        let first = DashboardIntegrationsStrings.app
        let second = DashboardIntegrationsStrings.app
        #expect(first === second)
    }
}
