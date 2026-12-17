import Foundation

/// JavaScript's conversions between numbers and strings.
///
/// States arrive as strings and the frontend decides what is a number with `Number(state)`, which
/// accepts and rejects different strings than `Double(_:)` does: an empty string is `0`, `"1e3"` is
/// a number, and `"nan"` or `"1_000"` are not.
enum JSNumber {
    /// `Number(string)`
    static func number(from string: String) -> Double {
        let trimmed = string.trimmingCharacters(in: whitespace)
        if trimmed.isEmpty {
            return 0
        }
        if let radix = radixLiteral(trimmed) {
            return radix
        }
        var unsigned = Substring(trimmed)
        var sign = 1.0
        if unsigned.hasPrefix("+") {
            unsigned = unsigned.dropFirst()
        } else if unsigned.hasPrefix("-") {
            unsigned = unsigned.dropFirst()
            sign = -1
        }
        if unsigned == infinity {
            return sign * .infinity
        }
        guard decimalLiteralLength(unsigned) == unsigned.count, let value = Double(String(unsigned)) else {
            return .nan
        }
        return sign * value
    }

    /// `parseFloat(string)`: the number the string starts with, whatever follows it.
    static func parseFloat(_ string: String) -> Double {
        var rest = Substring(string)
        while let first = rest.unicodeScalars.first, whitespace.contains(first) {
            rest = Substring(rest.unicodeScalars.dropFirst())
        }
        var sign = 1.0
        if rest.hasPrefix("+") {
            rest = rest.dropFirst()
        } else if rest.hasPrefix("-") {
            rest = rest.dropFirst()
            sign = -1
        }
        if rest.hasPrefix(infinity) {
            return sign * .infinity
        }
        let length = decimalLiteralLength(rest)
        guard length > 0, let value = Double(String(rest.prefix(length))) else {
            return .nan
        }
        return sign * value
    }

    /// `Number.isInteger(value)`
    static func isInteger(_ value: Double) -> Bool {
        value.isFinite && value.rounded(.towardZero) == value
    }

    /// `Math.round(value)`: halves go up, also below zero.
    static func round(_ value: Double) -> Double {
        (value + 0.5).rounded(.down)
    }

    /// `String(value)`, the shortest digits that read back as the same number.
    static func string(from value: Double) -> String {
        if value.isNaN {
            return "NaN"
        }
        if value.isInfinite {
            return value < 0 ? "-Infinity" : "Infinity"
        }
        if value == 0 {
            return "0"
        }
        // Swift prints the same shortest digits as JavaScript, but picks its notation differently
        // ("42.0", "1e+16"), so take the digits and the exponent and lay them out as JavaScript does.
        let description = "\(abs(value))"
        let pieces = description.split(separator: "e", maxSplits: 1)
        let mantissa = pieces.first.map(String.init) ?? description
        let exponent = pieces.count > 1 ? Int(pieces[1]) ?? 0 : 0
        let mantissaPieces = mantissa.split(separator: ".", maxSplits: 1, omittingEmptySubsequences: false)
        let integerDigits = mantissaPieces.first.map(String.init) ?? ""
        let fractionDigits = mantissaPieces.count > 1 ? String(mantissaPieces[1]) : ""
        var digits = Array(integerDigits + fractionDigits)
        // The position of the decimal point, counted from the first digit.
        var point = integerDigits.count + exponent
        while digits.count > 1, digits.first == "0" {
            digits.removeFirst()
            point -= 1
        }
        while digits.count > 1, digits.last == "0" {
            digits.removeLast()
        }
        let count = digits.count
        let sign = value < 0 ? "-" : ""
        if count <= point, point <= 21 {
            return sign + String(digits) + String(repeating: "0", count: point - count)
        }
        if point > 0, point <= 21 {
            return sign + String(digits[..<point]) + "." + String(digits[point...])
        }
        if point > -6, point <= 0 {
            return sign + "0." + String(repeating: "0", count: -point) + String(digits)
        }
        let power = point - 1
        let powerText = (power < 0 ? "-" : "+") + String(abs(power))
        if count == 1 {
            return sign + String(digits) + "e" + powerText
        }
        return sign + String(digits[0]) + "." + String(digits[1...]) + "e" + powerText
    }

    private static let infinity = "Infinity"

    /// What JavaScript trims before reading a number: its white space and line terminators.
    private static let whitespace: CharacterSet = {
        var set = CharacterSet.whitespacesAndNewlines
        set.insert(charactersIn: "\u{FEFF}\u{2028}\u{2029}")
        return set
    }()

    /// The length of the unsigned decimal literal at the start of the text: digits, an optional
    /// fraction and an optional exponent. Zero when it starts with none.
    private static func decimalLiteralLength(_ text: Substring) -> Int {
        let characters = Array(text.utf8)
        var index = 0
        func skipDigits() -> Int {
            let start = index
            while index < characters.count, characters[index] >= 48, characters[index] <= 57 {
                index += 1
            }
            return index - start
        }
        let integerDigits = skipDigits()
        var fractionDigits = 0
        if index < characters.count, characters[index] == 46 {
            let dot = index
            index += 1
            fractionDigits = skipDigits()
            if integerDigits == 0, fractionDigits == 0 {
                index = dot
            }
        }
        guard integerDigits > 0 || fractionDigits > 0 else {
            return 0
        }
        if index < characters.count, characters[index] == 101 || characters[index] == 69 {
            let mark = index
            index += 1
            if index < characters.count, characters[index] == 43 || characters[index] == 45 {
                index += 1
            }
            if skipDigits() == 0 {
                index = mark
            }
        }
        return index
    }

    /// `0x1f`, `0o17` and `0b101`, which `Number` reads and which take no sign.
    private static func radixLiteral(_ text: String) -> Double? {
        guard text.count > 2, text.hasPrefix("0") else {
            return nil
        }
        let radix: Double
        switch text.dropFirst().first {
        case "x", "X": radix = 16
        case "o", "O": radix = 8
        case "b", "B": radix = 2
        default: return nil
        }
        var result = 0.0
        for character in text.dropFirst(2) {
            guard let digit = character.hexDigitValue, Double(digit) < radix else {
                return .nan
            }
            result = result * radix + Double(digit)
        }
        return result
    }
}
