import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The Modbus panel's words in the app's language: in English each is
/// the kit's own, whatever it names or counts, so nothing the pages say changes with the
/// translation's wiring.
///
/// Generated with the translation (`integrations-gen/gen.py`) from the kit's declarations.
@MainActor
struct DashboardModbusStringsAppTests {
    private static let app = DashboardModbusStrings.app
    private static let kit = DashboardModbusStrings()

    // The words are read through key paths: the struct is large, and a test that copied it for
    // every word would need more stack than a test's thread has.
    private func same(_ word: KeyPath<DashboardModbusStrings, String>, _ name: String) {
        #expect(Self.app[keyPath: word] == Self.kit[keyPath: word], "\(name)")
    }

    private func same<Value>(
        _ word: KeyPath<DashboardModbusStrings, (Value) -> String>,
        _ value: Value,
        _ name: String
    ) {
        #expect(Self.app[keyPath: word](value) == Self.kit[keyPath: word](value), "\(name) of \(value)")
    }

    private func same<First, Second>(
        _ word: KeyPath<DashboardModbusStrings, (First, Second) -> String>,
        _ first: First,
        _ second: Second,
        _ name: String
    ) {
        let app = Self.app[keyPath: word](first, second)
        #expect(app == Self.kit[keyPath: word](first, second), "\(name) of \(first), \(second)")
    }

    private func same<First, Second, Third>(
        _ word: KeyPath<DashboardModbusStrings, (First, Second, Third) -> String>,
        _ values: (First, Second, Third),
        _ name: String
    ) {
        let app = Self.app[keyPath: word](values.0, values.1, values.2)
        #expect(app == Self.kit[keyPath: word](values.0, values.1, values.2), "\(name) of \(values)")
    }

    @Test func theWordsAreTheKitsInEnglish1() {
        same(\.title, "title")
        same(\.statusSummary, 0, 0, "statusSummary")
        same(\.statusSummary, 0, 1, "statusSummary")
        same(\.statusSummary, 0, 2, "statusSummary")
        same(\.statusSummary, 0, 7, "statusSummary")
        same(\.statusSummary, 1, 0, "statusSummary")
        same(\.statusSummary, 1, 1, "statusSummary")
        same(\.statusSummary, 1, 2, "statusSummary")
        same(\.statusSummary, 1, 7, "statusSummary")
        same(\.statusSummary, 2, 0, "statusSummary")
        same(\.statusSummary, 2, 1, "statusSummary")
        same(\.statusSummary, 2, 2, "statusSummary")
        same(\.statusSummary, 2, 7, "statusSummary")
        same(\.statusSummary, 7, 0, "statusSummary")
        same(\.statusSummary, 7, 1, "statusSummary")
        same(\.statusSummary, 7, 2, "statusSummary")
        same(\.statusSummary, 7, 7, "statusSummary")
        same(\.connections, "connections")
        same(\.connectionsDescription, "connectionsDescription")
        same(\.configuredInYaml, "configuredInYaml")
        same(\.stateConnected, "stateConnected")
        same(\.stateNotConnected, "stateNotConnected")
        same(\.stateOpen, "stateOpen")
        same(\.stateClosed, "stateClosed")
        same(\.noConnections, "noConnections")
        same(\.noConnectionsDescription, "noConnectionsDescription")
        same(\.loadingError, "loadingError")
        same(\.units, 0, "Beta", "units")
        same(\.units, 1, "Beta", "units")
        same(\.units, 2, "Beta", "units")
        same(\.units, 7, "Beta", "units")
        same(\.viewSerialPort, "viewSerialPort")
        same(\.transportTcp, "transportTcp")
        same(\.transportUdp, "transportUdp")
        same(\.transportSerial, "transportSerial")
    }
}
