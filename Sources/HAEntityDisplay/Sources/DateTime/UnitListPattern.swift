import Foundation

/// What a locale puts between the units of a duration, `Intl.ListFormat` with `type: "unit"`:
/// "1 day, 2 hours and 3 minutes" in one language, "1d 2h 3m" in the narrow form of another.
///
/// Foundation has no list format for units, but its duration format joins units with the same
/// ICU patterns. So the separators are read off a duration it formats, and can then join fields
/// that it would have carried over into each other.
struct UnitListPattern {
    /// Between the two items of a pair.
    var pair: String
    /// After the first of three or more items.
    var start: String
    /// Between the items in the middle.
    var middle: String
    /// Before the last of three or more items.
    var end: String

    func join(_ items: [String]) -> String {
        guard var result = items.first else {
            return ""
        }
        for (index, item) in items.enumerated().dropFirst() {
            let separator: String
            if items.count == 2 {
                separator = pair
            } else if index == 1 {
                separator = start
            } else if index == items.count - 1 {
                separator = end
            } else {
                separator = middle
            }
            result += Self.contextual(separator, before: item) + item
        }
        return result
    }

    /// The Hebrew "and" is a prefix, and takes a hyphen before anything that does not start with a
    /// Hebrew letter: a number, or a word in another script. ICU has this one rule in code rather
    /// than in its data.
    private static func contextual(_ separator: String, before item: String) -> String {
        let vav: Unicode.Scalar = "\u{05D5}"
        var conjunction = Substring(separator)
        if conjunction.hasSuffix("-") {
            conjunction = conjunction.dropLast()
        }
        guard conjunction.unicodeScalars.last == vav else {
            return separator
        }
        let startsWithHebrewLetter = item.unicodeScalars.first.map { (0x05D0 ... 0x05EA).contains($0.value) } ?? false
        return startsWithHebrewLetter ? String(conjunction) : conjunction + "-"
    }

    static func pattern(locale: Locale, width: Duration.UnitsFormatStyle.UnitWidth) -> UnitListPattern {
        let key = Key(locale: locale.identifier, width: String(describing: width))
        lock.lock()
        defer { lock.unlock() }
        if let pattern = patterns[key] {
            return pattern
        }
        let pattern = derive(locale: locale, width: width)
        patterns[key] = pattern
        return pattern
    }

    private struct Key: Hashable {
        var locale: String
        var width: String
    }

    private static let lock = NSLock()
    private static var patterns: [Key: UnitListPattern] = [:]

    private static func derive(locale: Locale, width: Duration.UnitsFormatStyle.UnitWidth) -> UnitListPattern {
        // 1 day, 2 hours, 3 minutes and 4 seconds: every field differs, so each is found once.
        let fields: [(DurationField, Double)] = [(.days, 1), (.hours, 2), (.minutes, 3), (.seconds, 4)]
        func format(_ fields: [(DurationField, Double)]) -> String {
            let total = fields.reduce(Duration.zero) { $0 + $1.0.duration($1.1) }
            return total.formatted(
                .units(allowed: Set(fields.map(\.0.unit)), width: width, zeroValueUnits: .hide).locale(locale)
            )
        }
        let items = fields.map { format([$0]) }
        let separatorsOfPair = separators(in: format(Array(fields.prefix(2))), between: Array(items.prefix(2)))
        let separatorsOfFour = separators(in: format(fields), between: items)
        // A locale whose list could not be taken apart reads like most do in the wide form.
        let fallback = width == .narrow ? " " : ", "
        return UnitListPattern(
            pair: separatorsOfPair?.first ?? fallback,
            start: separatorsOfFour?[0] ?? fallback,
            middle: separatorsOfFour?[1] ?? fallback,
            end: separatorsOfFour?[2] ?? fallback
        )
    }

    /// The text between the items of a list, or `nil` when the list is not just its items with
    /// text in between.
    private static func separators(in list: String, between items: [String]) -> [String]? {
        var separators: [String] = []
        var rest = Substring(list)
        for (index, item) in items.enumerated() {
            guard let range = rest.range(of: item, options: .literal) else {
                return nil
            }
            if index == 0 {
                guard range.lowerBound == rest.startIndex else {
                    return nil
                }
            } else {
                separators.append(String(rest[..<range.lowerBound]))
            }
            rest = rest[range.upperBound...]
        }
        return rest.isEmpty ? separators : nil
    }
}
