import Foundation

public extension LovelaceValue {
    /// The value under `key` of an object. `nil` when this is not an object, the key is missing or
    /// its value is null, which a configuration treats alike.
    subscript(key: String) -> LovelaceValue? {
        guard case let .object(object) = self, let value = object[key], value != .null else {
            return nil
        }
        return value
    }

    var isNull: Bool {
        self == .null
    }

    /// The text of a string. A number reads as its text too, because YAML turns an unquoted `5`
    /// into a number where the configuration means the state `"5"`.
    var stringValue: String? {
        switch self {
        case let .string(value):
            return value
        case let .number(value):
            if value.rounded() == value, abs(value) < 1e15 {
                return String(Int(value))
            }
            return String(value)
        default:
            return nil
        }
    }

    var boolValue: Bool? {
        guard case let .bool(value) = self else {
            return nil
        }
        return value
    }

    /// A number, or a string that holds one (`above: "20"`).
    var doubleValue: Double? {
        switch self {
        case let .number(value):
            return value
        case let .string(value):
            return Double(value)
        default:
            return nil
        }
    }

    var intValue: Int? {
        guard let value = doubleValue, value.rounded() == value, abs(value) < 1e15 else {
            return nil
        }
        return Int(value)
    }

    var arrayValue: [LovelaceValue]? {
        guard case let .array(value) = self else {
            return nil
        }
        return value
    }

    var objectValue: [String: LovelaceValue]? {
        guard case let .object(value) = self else {
            return nil
        }
        return value
    }

    /// A list of strings, where the configuration accepts one string as a list of one, as the
    /// frontend's `ensureArray` does.
    var stringArrayValue: [String]? {
        switch self {
        case let .array(values):
            return values.compactMap(\.stringValue)
        case .string, .number:
            return stringValue.map { [$0] }
        default:
            return nil
        }
    }

    /// A copy of an object with `values` set over its own keys. Null values are left out.
    func merging(_ values: [String: LovelaceValue]) -> LovelaceValue {
        var object = objectValue ?? [:]
        for (key, value) in values {
            object[key] = value.isNull ? nil : value
        }
        return .object(object)
    }
}
