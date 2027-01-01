import Foundation
import HADashboardPanelsKit

/// What the port's information copies: the port as the server sent it, as indented JSON
/// (`JSON.stringify(port, null, 2)`).
enum SerialPortInfoText {
    static func json(_ port: SerialPort) -> String {
        let value = port.value.anyValue
        guard JSONSerialization.isValidJSONObject(value),
              let data = try? JSONSerialization.data(
                  withJSONObject: value,
                  options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
              ),
              let text = String(data: data, encoding: .utf8) else {
            return ""
        }
        return text
    }
}
