import Foundation

/// A number to format, the frontend's `string | number`.
///
/// The two are not interchangeable: a state arrives as a string and keeps the decimals it was
/// written with (`"48.0"` stays `48.0`), while a number has no trailing zeros to keep.
public enum NumberInput: Hashable, Sendable {
    case number(Double)
    case string(String)

    /// `Number(num)`: the numeric value, or NaN when a string is not a number.
    public var number: Double {
        switch self {
        case let .number(number): return number
        case let .string(string): return JSNumber.number(from: string)
        }
    }

    /// The value as text, which is what is displayed when it cannot be formatted as a number.
    public var text: String {
        switch self {
        case let .number(number): return JSNumber.string(from: number)
        case let .string(string): return string
        }
    }
}

extension NumberInput: ExpressibleByFloatLiteral, ExpressibleByIntegerLiteral, ExpressibleByStringLiteral {
    public init(floatLiteral value: Double) {
        self = .number(value)
    }

    public init(integerLiteral value: Int) {
        self = .number(Double(value))
    }

    public init(stringLiteral value: String) {
        self = .string(value)
    }
}
