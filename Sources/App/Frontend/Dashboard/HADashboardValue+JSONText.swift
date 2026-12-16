import Foundation
import Shared

extension HADashboardValue {
    /// Reads JSON text, as the dashboards' App Intents hand a server's reply back.
    ///
    /// - Returns: `nil` when there is no text or it is not JSON.
    init?(jsonText: String?) {
        guard let jsonText, let value = try? HADashboardValue(json: Data(jsonText.utf8)) else {
            return nil
        }
        self = value
    }

    /// The value as JSON text, for an App Intent's parameter. `nil` when it cannot be written as
    /// JSON.
    var jsonText: String? {
        let object = anyValue
        guard JSONSerialization.isValidJSONObject(object),
              let data = try? JSONSerialization.data(withJSONObject: object) else {
            return nil
        }
        return String(decoding: data, as: UTF8.self)
    }
}
