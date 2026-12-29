import HADashboardPanelsKit
import SFSafeSymbols

/// Something an integration offers to do with a device, on the device's page (`DeviceAction`).
struct IntegrationDeviceBlockAction: Equatable, Identifiable {
    /// What a tap does.
    enum Kind: Equatable {
        /// Goes to a page by its address on the server.
        case link(address: String)
        case sheet(IntegrationDeviceSheet)
        /// Removes a Zigbee device from its network, after asking; the page is then left.
        case removeZHADevice(ieee: String)
        /// Takes a device SmartStart waits for off the list, after asking.
        case unprovisionZWaveDevice(entryId: String, dsk: String)
    }

    let id: String
    let title: String
    let symbol: SFSymbol
    /// Whether the frontend draws the action as a warning (`classes: "warning"`).
    var isWarning = false
    let kind: Kind
}
