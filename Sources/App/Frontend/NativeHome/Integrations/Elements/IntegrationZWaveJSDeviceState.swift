import HADashboardPanelsKit

/// What the server says of a Z-Wave device, as its page asks for it: the entry whose network it
/// is on, its node, its place among the devices SmartStart knows, and the device database's
/// comments.
struct IntegrationZWaveJSDeviceState: Equatable {
    var entryId: String
    var entryTitle: String
    /// Whether the server has more than one Z-Wave network, when the block names the device's.
    var hasMultipleEntries = false
    var node: ZWaveJSNode?
    var provisioningEntry: ZWaveJSProvisioningEntry?
    var alerts: ZWaveJSNodeAlerts?
    /// Whether the entry's controller reaches Long Range devices, which the dialog that adds a
    /// device asks about.
    var supportsLongRange = false
}
