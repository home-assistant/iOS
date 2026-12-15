import Foundation

public extension LovelaceValue {
    /// Reads what `JSONSerialization`, a YAML loader or a WebSocket reply produces: dictionaries,
    /// arrays, strings, numbers, booleans and `NSNull`. Anything else becomes its description.
    init(any value: Any?) {
        switch value {
        case nil, is NSNull:
            self = .null
        case let value as LovelaceValue:
            self = value
        case let value as String:
            self = .string(value)
        case let value as NSNumber:
            // `NSNumber` bridges to `Bool` for 0 and 1 as well, so the boolean is told apart by its
            // class rather than by a cast.
            if type(of: value) == type(of: NSNumber(value: true)) {
                self = .bool(value.boolValue)
            } else {
                self = .number(value.doubleValue)
            }
        case let value as [Any?]:
            self = .array(value.map { LovelaceValue(any: $0) })
        case let value as [String: Any?]:
            self = .object(value.compactMapValues { item in
                let converted = LovelaceValue(any: item)
                return converted.isNull ? nil : converted
            })
        case let value as [AnyHashable: Any?]:
            var object: [String: LovelaceValue] = [:]
            for (key, item) in value {
                let converted = LovelaceValue(any: item)
                if !converted.isNull {
                    object[String(describing: key.base)] = converted
                }
            }
            self = .object(object)
        case let value as Date:
            self = .string(ISO8601DateFormatter().string(from: value))
        case let value?:
            self = .string(String(describing: value))
        }
    }

    /// The value as Foundation objects, for a service call's data or `JSONSerialization`.
    var anyValue: Any {
        switch self {
        case .null:
            return NSNull()
        case let .bool(value):
            return value
        case let .number(value):
            if value.rounded() == value, abs(value) < 1e15 {
                return Int(value)
            }
            return value
        case let .string(value):
            return value
        case let .array(values):
            return values.map(\.anyValue)
        case let .object(object):
            return object.mapValues(\.anyValue)
        }
    }
}
