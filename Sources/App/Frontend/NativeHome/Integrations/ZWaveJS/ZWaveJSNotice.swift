import Foundation
import HADashboardPanelsKit

/// Something a Z-Wave page tells in an alert with one button (`showAlertDialog`): a title and
/// what it says.
struct ZWaveJSNotice: Identifiable {
    let id = UUID()
    let title: String
    let text: String
}
