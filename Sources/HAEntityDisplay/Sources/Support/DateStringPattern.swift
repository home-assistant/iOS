import Foundation

/// The frontend's tests for whether a string is a date (`src/common/string/is_date.ts`) or a
/// timestamp (`is_timestamp.ts`), with the same regular expressions.
enum DateStringPattern {
    /// Whether the string is a date such as `2023-10-10`, or starts with one when
    /// `allowCharsAfterDate` is set.
    static func isDate(_ input: String, allowCharsAfterDate: Bool = false) -> Bool {
        matches(allowCharsAfterDate ? dateStart : dateOnly, input)
    }

    /// Whether the string is a date followed by a time, such as `2023-10-10T10:10:10+00:00`.
    static func isTimestamp(_ input: String) -> Bool {
        matches(timestamp, input)
    }

    private static let datePattern = #"^\d{4}-(0[1-9]|1[0-2])-([12]\d|0[1-9]|3[01])"#

    private static let dateOnly = try? NSRegularExpression(pattern: datePattern + "$")
    private static let dateStart = try? NSRegularExpression(pattern: datePattern)
    /// The frontend's expression (https://regex101.com/r/kc5C14/3): a date, a `T` or a blank, a
    /// time with optional minutes, seconds and fraction, and an optional offset.
    private static let timestamp = try? NSRegularExpression(pattern: [
        datePattern,
        #"[T| ]"#,
        #"(((([01]\d|2[0-3])((:?)[0-5]\d)?|24:?00)([.,]\d+(?!:))?)(\8[0-5]\d([.,]\d+)?)?"#,
        #"([zZ]|([+-])([01]\d|2[0-3]):?([0-5]\d)?)?)$"#,
    ].joined())

    private static func matches(_ expression: NSRegularExpression?, _ input: String) -> Bool {
        guard let expression else {
            return false
        }
        let range = NSRange(input.startIndex ..< input.endIndex, in: input)
        return expression.firstMatch(in: input, range: range) != nil
    }
}
