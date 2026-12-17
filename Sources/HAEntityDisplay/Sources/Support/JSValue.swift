import Foundation

/// A value as JavaScript sees it.
///
/// The frontend decides how to display an attribute by asking what it is (`typeof`, `Array.isArray`,
/// truthiness) and by converting it (`Number(...)`, `JSON.stringify(...)`). Attributes arrive here
/// as `JSONSerialization` produces them, so this gives them the same answers.
enum JSValue {
    case undefined
    case null
    case bool(Bool)
    case number(Double)
    case string(String)
    case array([Any])
    case object([String: Any])

    init(_ value: Any?) {
        guard let value else {
            self = .undefined
            return
        }
        switch value {
        case is NSNull:
            self = .null
        case let string as String:
            self = .string(string)
        case let number as NSNumber:
            // A JSON `true` is an NSNumber too, and only its type tells it from a 1.
            if CFGetTypeID(number) == CFBooleanGetTypeID() {
                self = .bool(number.boolValue)
            } else {
                self = .number(number.doubleValue)
            }
        case let array as [Any]:
            self = .array(array)
        case let object as [String: Any]:
            self = .object(object)
        case let optional as Any?:
            // An Optional that was boxed into Any, which JSONSerialization never produces.
            if let unwrapped = optional {
                self = .string(String(describing: unwrapped))
            } else {
                self = .undefined
            }
        }
    }

    /// `value == null`: either of JavaScript's two empty values.
    var isNullish: Bool {
        switch self {
        case .undefined, .null: return true
        default: return false
        }
    }

    /// `!!value`
    var isTruthy: Bool {
        switch self {
        case .undefined, .null: return false
        case let .bool(bool): return bool
        case let .number(number): return !(number == 0 || number.isNaN)
        case let .string(string): return !string.isEmpty
        case .array, .object: return true
        }
    }

    /// `value instanceof Object`
    var isObject: Bool {
        switch self {
        case .array, .object: return true
        default: return false
        }
    }

    /// `Number(value)`
    var number: Double {
        switch self {
        case .undefined: return .nan
        case .null: return 0
        case let .bool(bool): return bool ? 1 : 0
        case let .number(number): return number
        case let .string(string): return JSNumber.number(from: string)
        case let .array(array):
            // An array converts through its string: [] is "", [5] is "5".
            switch array.count {
            case 0: return 0
            case 1: return JSNumber.number(from: JSValue(array[0]).string)
            default: return .nan
            }
        case .object: return .nan
        }
    }

    /// `String(value)`, which is also what joining a list of parts does to a value.
    var string: String {
        switch self {
        case .undefined: return "undefined"
        case .null: return "null"
        case let .bool(bool): return bool ? "true" : "false"
        case let .number(number): return JSNumber.string(from: number)
        case let .string(string): return string
        case let .array(array):
            return array.map { element -> String in
                let value = JSValue(element)
                return value.isNullish ? "" : value.string
            }.joined(separator: ",")
        case .object: return "[object Object]"
        }
    }

    /// `JSON.stringify(value)`.
    ///
    /// The keys of an object come out sorted. JavaScript keeps them in the order the server sent
    /// them, which a Swift dictionary no longer knows.
    var json: String {
        switch self {
        case .undefined, .null: return "null"
        case let .bool(bool): return bool ? "true" : "false"
        case let .number(number): return number.isFinite ? JSNumber.string(from: number) : "null"
        case let .string(string): return Self.quoted(string)
        case let .array(array):
            return "[" + array.map { JSValue($0).json }.joined(separator: ",") + "]"
        case let .object(object):
            let members = object.keys.sorted().map { key in
                Self.quoted(key) + ":" + JSValue(object[key]).json
            }
            return "{" + members.joined(separator: ",") + "}"
        }
    }

    private static func quoted(_ string: String) -> String {
        var result = "\""
        for scalar in string.unicodeScalars {
            switch scalar {
            case "\"": result += "\\\""
            case "\\": result += "\\\\"
            case "\u{08}": result += "\\b"
            case "\u{0C}": result += "\\f"
            case "\n": result += "\\n"
            case "\r": result += "\\r"
            case "\t": result += "\\t"
            default:
                if scalar.value < 0x20 {
                    let hex = String(scalar.value, radix: 16)
                    result += "\\u" + String(repeating: "0", count: 4 - hex.count) + hex
                } else {
                    result.unicodeScalars.append(scalar)
                }
            }
        }
        return result + "\""
    }
}
