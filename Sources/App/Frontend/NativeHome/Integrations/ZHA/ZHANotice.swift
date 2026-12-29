import Foundation
import HADashboardPanelsKit

/// Something a Zigbee page tells in an alert with one button (`showAlertDialog`): a title and
/// what it says.
struct ZHANotice: Identifiable {
    let id = UUID()
    let title: String
    let text: String
}
