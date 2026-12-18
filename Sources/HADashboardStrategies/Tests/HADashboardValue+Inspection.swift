import Foundation
import HADashboardKit

/// Short ways for the tests to read a generated configuration.
extension HADashboardValue {
    /// The items of the array under `key`, empty when there is none.
    func list(_ key: String) -> [HADashboardValue] {
        self[key]?.arrayValue ?? []
    }

    /// The text of every heading card under `cards`, in order.
    var headings: [String] {
        list("cards").filter { $0["type"]?.stringValue == "heading" }.compactMap { $0["heading"]?.stringValue }
    }

    /// The entity of every card under `cards` that has one, in order.
    var cardEntities: [String] {
        list("cards").compactMap { $0["entity"]?.stringValue }
    }

    /// The `type` of every card under `cards`, in order.
    var cardTypes: [String] {
        list("cards").compactMap { $0["type"]?.stringValue }
    }

    /// The configuration as JSON with sorted keys, which is what the snapshots hold.
    var prettyJSON: String {
        let options: JSONSerialization.WritingOptions = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        guard let data = try? JSONSerialization.data(withJSONObject: anyValue, options: options) else {
            return "\(self)"
        }
        return String(decoding: data, as: UTF8.self)
    }
}
