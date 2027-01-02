import Foundation
import HADashboardPanelsKit

/// What the port's information copies: the port as the server sent it, as indented JSON
/// (`JSON.stringify(port, null, 2)`).
enum SerialPortInfoText {
    static func json(_ port: SerialPort) -> String {
        let data = try? JSONSerialization.data(
            withJSONObject: port.value.anyValue,
            options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        )
        return data.map { String(decoding: $0, as: UTF8.self) } ?? ""
    }
}
