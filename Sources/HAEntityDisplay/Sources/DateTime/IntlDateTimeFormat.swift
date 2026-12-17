import Foundation

/// `new Intl.DateTimeFormat(locale, options)` on top of `DateFormatter`.
///
/// A browser turns the options into an ICU skeleton, asks ICU's pattern generator for the locale's
/// pattern and formats with it. `DateFormatter` templates do the same with the same data, so this
/// builds the skeleton the browser would and repeats the three things browsers do around ICU:
/// matching the hour's digits to the request, forcing the hour cycle, and writing plain spaces.
struct IntlDateTimeFormat {
    /// A piece of a formatted date, an element of `formatToParts`.
    struct Part: Hashable {
        enum PartType: Hashable {
            case weekday
            case era
            case year
            case month
            case day
            case dayPeriod
            case hour
            case minute
            case second
            case fractionalSecond
            case timeZoneName
            case literal
        }

        var type: PartType
        var value: String
    }

    private let locale: Locale
    private let timeZone: TimeZone
    private let pattern: String

    init(locale: Locale, options: IntlDateTimeFormatOptions, timeZone: TimeZone) {
        self.locale = locale
        self.timeZone = timeZone
        self.pattern = Self.cache.pattern(locale: locale, options: options)
    }

    func format(_ date: Date) -> String {
        Self.plainSpaces(Self.cache.formatter(locale: locale, pattern: pattern, timeZone: timeZone).string(from: date))
    }

    func formatToParts(_ date: Date) -> [Part] {
        Self.tokens(of: pattern).map { token in
            switch token {
            case let .literal(text):
                return Part(type: .literal, value: Self.plainSpaces(text))
            case let .field(symbol, count):
                let field = String(repeating: symbol, count: count)
                let formatter = Self.cache.formatter(locale: locale, pattern: field, timeZone: timeZone)
                return Part(type: Self.partType(of: symbol), value: Self.plainSpaces(formatter.string(from: date)))
            }
        }
    }

    // MARK: - Pattern

    private enum Token {
        case literal(String)
        case field(Character, Int)
    }

    private static let cache = Cache()

    /// The pattern a browser formats with for these options.
    fileprivate static func makePattern(locale: Locale, options: IntlDateTimeFormatOptions) -> String {
        let template = DateFormatter.dateFormat(fromTemplate: options.skeleton, options: 0, locale: locale) ?? ""
        guard let hour = options.hour else {
            return template
        }
        // Whether the locale itself tells time on a 24 hour clock.
        let localeUses24Hours = (DateFormatter.dateFormat(fromTemplate: "j", options: 0, locale: locale) ?? "")
            .contains { $0 == "H" || $0 == "k" }
        var pattern = ""
        for token in tokens(of: template) {
            switch token {
            case let .literal(text):
                pattern += quoted(text)
            case let .field(symbol, count):
                guard hourSymbols.contains(symbol) else {
                    pattern += String(repeating: symbol, count: count)
                    continue
                }
                // Browsers ask ICU to match the hour's digits to the request, which Foundation
                // does not: "2-digit" is always two, and a "numeric" 24 hour clock has one where 24
                // hours is the locale's own clock. A locale on a 12 hour clock keeps what its data
                // says for 24 hours, which is why English reads 09:15.
                var length = count
                switch hour {
                case .twoDigit:
                    length = 2
                case .numeric:
                    if options.hourCycle == .h23, localeUses24Hours {
                        length = 1
                    }
                }
                // Browsers also replace the hour letter, so a locale that counts 0 to 11 ("K")
                // still shows 12 when asked for a 12 hour clock.
                let cycleSymbol: Character = options.hourCycle == nil ? symbol : options.hourSymbol
                pattern += String(repeating: cycleSymbol, count: length)
            }
        }
        return pattern
    }

    private static let hourSymbols: Set<Character> = ["h", "H", "k", "K"]

    /// Splits a date pattern into its fields and the text between them.
    private static func tokens(of pattern: String) -> [Token] {
        var tokens: [Token] = []
        var literal = ""
        var inQuote = false
        let characters = Array(pattern)
        var index = 0
        func flushLiteral() {
            if !literal.isEmpty {
                tokens.append(.literal(literal))
                literal = ""
            }
        }
        while index < characters.count {
            let character = characters[index]
            if character == "'" {
                if index + 1 < characters.count, characters[index + 1] == "'" {
                    // Two quotes are one quote character, inside or outside quoted text.
                    literal.append("'")
                    index += 2
                    continue
                }
                inQuote.toggle()
                index += 1
            } else if !inQuote, character.isASCII, character.isLetter {
                flushLiteral()
                var count = 1
                while index + count < characters.count, characters[index + count] == character {
                    count += 1
                }
                tokens.append(.field(character, count))
                index += count
            } else {
                literal.append(character)
                index += 1
            }
        }
        flushLiteral()
        return tokens
    }

    private static func quoted(_ literal: String) -> String {
        guard literal.contains(where: { $0.isASCII && $0.isLetter }) || literal.contains("'") else {
            return literal
        }
        return "'" + literal.replacingOccurrences(of: "'", with: "''") + "'"
    }

    private static func partType(of symbol: Character) -> Part.PartType {
        switch symbol {
        case "G": return .era
        case "y", "Y", "u", "U", "r": return .year
        case "M", "L": return .month
        case "d": return .day
        case "E", "e", "c": return .weekday
        case "a", "b", "B": return .dayPeriod
        case "h", "H", "k", "K": return .hour
        case "m": return .minute
        case "s": return .second
        case "S": return .fractionalSecond
        case "z", "Z", "O", "v", "V", "X", "x": return .timeZoneName
        default: return .literal
        }
    }

    /// Browsers replace the narrow no-break space and the thin space that newer ICU data puts in
    /// times (before "AM") with a plain space, because web pages broke on them.
    private static func plainSpaces(_ text: String) -> String {
        guard text.unicodeScalars.contains(where: { $0 == "\u{202F}" || $0 == "\u{2009}" }) else {
            return text
        }
        return text
            .replacingOccurrences(of: "\u{202F}", with: " ")
            .replacingOccurrences(of: "\u{2009}", with: " ")
    }

    // MARK: - Cache

    /// Patterns and formatters are costly to make and the same few are asked for on every render,
    /// which is why the frontend memoizes its formatters too.
    private final class Cache: @unchecked Sendable {
        private struct PatternKey: Hashable {
            var locale: String
            var options: IntlDateTimeFormatOptions
        }

        private struct FormatterKey: Hashable {
            var locale: String
            var pattern: String
            var timeZone: String
        }

        private let lock = NSLock()
        private var patterns: [PatternKey: String] = [:]
        private var formatters: [FormatterKey: DateFormatter] = [:]

        func pattern(locale: Locale, options: IntlDateTimeFormatOptions) -> String {
            let key = PatternKey(locale: locale.identifier, options: options)
            lock.lock()
            defer { lock.unlock() }
            if let pattern = patterns[key] {
                return pattern
            }
            let pattern = IntlDateTimeFormat.makePattern(locale: locale, options: options)
            patterns[key] = pattern
            return pattern
        }

        func formatter(locale: Locale, pattern: String, timeZone: TimeZone) -> DateFormatter {
            let key = FormatterKey(locale: locale.identifier, pattern: pattern, timeZone: timeZone.identifier)
            lock.lock()
            defer { lock.unlock() }
            if let formatter = formatters[key] {
                return formatter
            }
            let formatter = DateFormatter()
            formatter.locale = locale
            formatter.timeZone = timeZone
            formatter.dateFormat = pattern
            formatters[key] = formatter
            return formatter
        }
    }
}
