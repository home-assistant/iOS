import Foundation
import HADashboardPanelsKit
import SwiftUI

/// What the Bluetooth panel's pages keep of what the server tells them: the advertisements, the
/// scanners, their connection slots and modes as the subscriptions send them, and the devices and
/// config entries the adapters are found in. Each page follows what it draws, as the frontend's
/// pages each subscribe to what they need.
@MainActor
final class BluetoothPanelModel: ObservableObject {
    @Published private(set) var advertisements = BluetoothAdvertisements()
    @Published private(set) var scanners = BluetoothScanners()
    /// The scanners' connection slots, by scanner.
    @Published private(set) var allocations: [String: BluetoothAllocation] = [:]
    /// The scanners' modes, by scanner.
    @Published private(set) var scannerStates: [String: BluetoothScannerState] = [:]
    /// The device registry; `nil` until it is read.
    @Published private(set) var devices: [ConfigDevice]?
    /// The config entries asked for; `nil` until they are read.
    @Published private(set) var entries: [ConfigEntry]?
    /// Why the config entries could not be read.
    @Published private(set) var entriesError: String?

    var bluetoothEntries: [ConfigEntry] {
        (entries ?? []).filter { $0.domain == "bluetooth" }
    }

    /// The adapters; `nil` until both the entries and the devices are read.
    var adapters: BluetoothAdapters? {
        guard let entries, let devices else {
            return nil
        }
        return BluetoothAdapters(devices: devices, entries: entries.filter { $0.domain == "bluetooth" })
    }

    /// The devices that have a Bluetooth connection, by its address.
    var devicesByAddress: [String: ConfigDevice] {
        BluetoothAdapters.devicesByAddress(devices ?? [])
    }

    var summary: BluetoothSummary {
        BluetoothSummary(
            adapterCount: adapters?.enabled.count,
            allocations: Array(allocations.values),
            states: Array(scannerStates.values)
        )
    }

    func followAdvertisements(on host: some DashboardIntegrationsHost) async {
        for await message in host.integrationsEvents(.bluetooth(.advertisements)) {
            advertisements.apply(message)
        }
    }

    func followScanners(on host: some DashboardIntegrationsHost) async {
        for await message in host.integrationsEvents(.bluetooth(.scannerDetails)) {
            scanners.apply(message)
        }
    }

    func followAllocations(on host: some DashboardIntegrationsHost) async {
        for await message in host.integrationsEvents(.bluetooth(.connectionAllocations(configEntryId: nil))) {
            for allocation in BluetoothAllocation.list(from: message) {
                allocations[allocation.source] = allocation
            }
        }
    }

    func followScannerStates(on host: some DashboardIntegrationsHost) async {
        for await message in host.integrationsEvents(.bluetooth(.scannerState(configEntryId: nil))) {
            if let state = BluetoothScannerState(value: message) {
                scannerStates[state.source] = state
            }
        }
    }

    func loadDevices(on host: some DashboardIntegrationsHost) async {
        if case let .success(value) = await host.integrations(.bluetooth(.devices)) {
            devices = ConfigDevice.list(from: value)
        } else if devices == nil {
            devices = []
        }
    }

    /// - Parameter domain: `bluetooth` for the dashboard, `nil` for the adapters' page, which
    ///   reads every entry.
    func loadEntries(domain: String?, on host: some DashboardIntegrationsHost, unknownError: String) async {
        entriesError = nil
        switch await host.integrations(.bluetooth(.configEntries(domain: domain))) {
        case let .success(value):
            entries = ConfigEntry.list(from: value)
        case let .failure(error):
            entriesError = error.message ?? unknownError
        }
    }

    /// What a scanner is called in the monitors: its device's name, else the scanner's own, else
    /// its address, with its area after it when it has one.
    func sourceName(of source: String, areaName: (String) -> String?) -> String {
        let device = devicesByAddress[source]
        let name = device?.displayName.flatMap { $0.isEmpty ? nil : $0 }
            ?? scanners[source].map(\.name).flatMap { $0.isEmpty ? nil : $0 }
            ?? source
        guard let area = device?.areaId.flatMap(areaName) else {
            return name
        }
        return "\(name) (\(area))"
    }

    /// The name of the device an address is, when the registry knows it.
    func deviceName(of address: String) -> String? {
        devicesByAddress[address]?.displayName.flatMap { $0.isEmpty ? nil : $0 }
    }
}
