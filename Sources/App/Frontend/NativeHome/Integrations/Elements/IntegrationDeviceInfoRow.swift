import Foundation
import HADashboardPanelsKit

/// A line of what an integration says of a device (`ha-device-info-*`): what it is, and its value.
struct IntegrationDeviceInfoRow: Equatable, Identifiable {
    let label: String
    let value: String

    var id: String { label }
}
