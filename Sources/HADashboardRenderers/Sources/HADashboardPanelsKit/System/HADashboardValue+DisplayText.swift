import Foundation
import HADashboardUIKit

extension HADashboardValue {
    /// The value as the developer tools write one: a mapping or a list as YAML, anything else as
    /// its text.
    var displayText: String {
        switch self {
        case let .object(object):
            YAMLText.text(object.keys.sorted().map { (key: $0, value: object[$0]?.foundationValue) })
        case .array:
            // A list under a key, without the key and the indent it gives the items.
            YAMLText.text([(key: "list", value: foundationValue)])
                .split(separator: "\n", omittingEmptySubsequences: false)
                .dropFirst()
                .map { $0.dropFirst(2) }
                .joined(separator: "\n")
        case .null:
            ""
        case let .bool(value):
            value ? "true" : "false"
        case .number, .string:
            stringValue ?? ""
        }
    }

    /// The value as Foundation holds it, for what writes Foundation values.
    var foundationValue: Any? {
        switch self {
        case .null: nil
        case let .bool(value): value
        case let .number(value): value
        case let .string(value): value
        case let .array(values): values.compactMap(\.foundationValue)
        case let .object(object): object.compactMapValues(\.foundationValue)
        }
    }
}
