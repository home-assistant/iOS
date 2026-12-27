import Foundation
import HADashboardPanelsKit

/// What the device information copies: the advertisement as the server sent it, as JSON
/// (`JSON.stringify(entry)`).
enum BluetoothDeviceInfoText {
    static func json(_ value: HADashboardValue) -> String {
        guard JSONSerialization.isValidJSONObject(value.anyValue),
              let data = try? JSONSerialization.data(withJSONObject: value.anyValue, options: [.sortedKeys]),
              let text = String(data: data, encoding: .utf8) else {
            return ""
        }
        return text
    }
}
