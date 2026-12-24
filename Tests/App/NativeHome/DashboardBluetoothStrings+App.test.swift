import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The Bluetooth panel's words in the app's language: in English each is
/// the kit's own, whatever it names or counts, so nothing the pages say changes with the
/// translation's wiring.
///
/// Generated with the translation (`integrations-gen/gen.py`) from the kit's declarations.
@MainActor
struct DashboardBluetoothStringsAppTests {
    private static let app = DashboardBluetoothStrings.app
    private static let kit = DashboardBluetoothStrings()

    // The words are read through key paths: the struct is large, and a test that copied it for
    // every word would need more stack than a test's thread has.
    private func same(_ word: KeyPath<DashboardBluetoothStrings, String>, _ name: String) {
        #expect(Self.app[keyPath: word] == Self.kit[keyPath: word], "\(name)")
    }

    private func same<Value>(
        _ word: KeyPath<DashboardBluetoothStrings, (Value) -> String>,
        _ value: Value,
        _ name: String
    ) {
        #expect(Self.app[keyPath: word](value) == Self.kit[keyPath: word](value), "\(name) of \(value)")
    }

    private func same<First, Second>(
        _ word: KeyPath<DashboardBluetoothStrings, (First, Second) -> String>,
        _ first: First,
        _ second: Second,
        _ name: String
    ) {
        let app = Self.app[keyPath: word](first, second)
        #expect(app == Self.kit[keyPath: word](first, second), "\(name) of \(first), \(second)")
    }

    private func same<First, Second, Third>(
        _ word: KeyPath<DashboardBluetoothStrings, (First, Second, Third) -> String>,
        _ values: (First, Second, Third),
        _ name: String
    ) {
        let app = Self.app[keyPath: word](values.0, values.1, values.2)
        #expect(app == Self.kit[keyPath: word](values.0, values.1, values.2), "\(name) of \(values)")
    }

    @Test func theWordsAreTheKitsInEnglish1() {
        same(\.title, "title")
        same(\.adaptersCount, 0, "adaptersCount")
        same(\.adaptersCount, 1, "adaptersCount")
        same(\.adaptersCount, 2, "adaptersCount")
        same(\.adaptersCount, 7, "adaptersCount")
        same(\.connectionsCount, 0, "connectionsCount")
        same(\.connectionsCount, 1, "connectionsCount")
        same(\.connectionsCount, 2, "connectionsCount")
        same(\.connectionsCount, 7, "connectionsCount")
        same(\.advertisementsCount, 0, "advertisementsCount")
        same(\.advertisementsCount, 1, "advertisementsCount")
        same(\.advertisementsCount, 2, "advertisementsCount")
        same(\.advertisementsCount, 7, "advertisementsCount")
        same(\.statusOnline, "statusOnline")
        same(\.statusWarning, "statusWarning")
        same(\.statusOffline, "statusOffline")
        same(\.connectionsSummary, 0, 0, "connectionsSummary")
        same(\.connectionsSummary, 0, 1, "connectionsSummary")
        same(\.connectionsSummary, 0, 2, "connectionsSummary")
        same(\.connectionsSummary, 0, 7, "connectionsSummary")
        same(\.connectionsSummary, 1, 0, "connectionsSummary")
        same(\.connectionsSummary, 1, 1, "connectionsSummary")
        same(\.connectionsSummary, 1, 2, "connectionsSummary")
        same(\.connectionsSummary, 1, 7, "connectionsSummary")
        same(\.connectionsSummary, 2, 0, "connectionsSummary")
        same(\.connectionsSummary, 2, 1, "connectionsSummary")
        same(\.connectionsSummary, 2, 2, "connectionsSummary")
        same(\.connectionsSummary, 2, 7, "connectionsSummary")
        same(\.connectionsSummary, 7, 0, "connectionsSummary")
        same(\.connectionsSummary, 7, 1, "connectionsSummary")
        same(\.connectionsSummary, 7, 2, "connectionsSummary")
        same(\.connectionsSummary, 7, 7, "connectionsSummary")
        same(\.adapterInfoTitle, "adapterInfoTitle")
        same(\.myNetwork, "myNetwork")
        same(\.showMap, "showMap")
        same(\.advertisements, "advertisements")
        same(\.connections, "connections")
        same(\.visualization, "visualization")
        same(\.disabledByUser, "disabledByUser")
        same(\.manageIntegration, "manageIntegration")
        same(\.optionFlow, "optionFlow")
        same(\.sourceOptionFlow, "Alpha", "sourceOptionFlow")
        same(\.noConnections, "noConnections")
        same(\.activeConnections, "activeConnections")
        same(\.noAdvertisementsFound, "noAdvertisementsFound")
    }

    @Test func theWordsAreTheKitsInEnglish2() {
        same(\.noConnectionSlotAllocations, "noConnectionSlotAllocations")
        same(\.noConnectionSlots, "noConnectionSlots")
        same(\.noScannerStateAvailable, "noScannerStateAvailable")
        same(\.scannerStateUnknown, "scannerStateUnknown")
        same(\.scanningModeNone, "scanningModeNone")
        same(\.scanningModeActive, "scanningModeActive")
        same(\.scanningModePassive, "scanningModePassive")
        same(\.scanningModeActiveLabel, "scanningModeActiveLabel")
        same(\.scanningModePassiveLabel, "scanningModePassiveLabel")
        same(\.scanningModeAutoWithCurrent, "Alpha", "scanningModeAutoWithCurrent")
        same(\.scanningModeNoneLabel, "scanningModeNoneLabel")
        same(\.scannerModeMismatch, ("Alpha", "Beta", "Gamma"), "scannerModeMismatch")
        same(\.scannerModeMismatchRemote, "scannerModeMismatchRemote")
        same(\.scannerModeMismatchUSB, "scannerModeMismatchUSB")
        same(\.scannerModeMismatchUART, "scannerModeMismatchUART")
        same(\.address, "address")
        same(\.name, "name")
        same(\.source, "source")
        same(\.rssi, "rssi")
        same(\.sourceAddress, "sourceAddress")
        same(\.updated, "updated")
        same(\.device, "device")
        same(\.deviceInformation, "deviceInformation")
        same(\.openDevice, "openDevice")
        same(\.advertisementData, "advertisementData")
        same(\.manufacturerData, "manufacturerData")
        same(\.serviceData, "serviceData")
        same(\.serviceUUIDs, "serviceUUIDs")
        same(\.rawAdvertisement, "rawAdvertisement")
        same(\.copyToClipboard, "copyToClipboard")
        same(\.area, "area")
        same(\.scanners, "scanners")
        same(\.knownDevices, "knownDevices")
        same(\.unknownDevices, "unknownDevices")
        same(\.retry, "retry")
        same(\.unknownError, "unknownError")
        same(\.enable, "enable")
        same(\.enableRestartConfirm, "enableRestartConfirm")
        same(\.enableError, "enableError")
        same(\.core, "core")
    }
}
