import Foundation
import HADashboardPanelsKit

/// Something the adapters' page says in an alert after enabling an adapter (`showAlertDialog`):
/// that a restart is needed, or that it failed.
struct BluetoothNotice: Identifiable {
    let id = UUID()
    var title: String?
    let text: String
}
