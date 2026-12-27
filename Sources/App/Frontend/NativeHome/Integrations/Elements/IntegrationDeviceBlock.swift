import HADashboardPanelsKit

/// What one integration adds to a device's page: its alerts, what it says of the device
/// (`ha-device-info-<integration>`, under the block's title) and what it offers to do with it
/// (`device-actions.ts`).
struct IntegrationDeviceBlock: Equatable, Identifiable {
    let id: IntegrationDeviceDomain
    /// The title of the frontend's expansion panel; the integration's name where it has none.
    let title: String
    var alerts: [IntegrationDeviceAlert] = []
    var rows: [IntegrationDeviceInfoRow] = []
    var actions: [IntegrationDeviceBlockAction] = []

    /// Whether the integration has nothing to add for this device.
    var isEmpty: Bool {
        alerts.isEmpty && rows.isEmpty && actions.isEmpty
    }
}
