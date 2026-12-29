import Foundation

/// Fills in the frontend's messages, which Lokalise hands over as they are written there:
/// `{name}`, `{count, plural, =0 {none} one {# device} other {# devices}}` and
/// `{kind, select, light {Light} other {Entity}}`.
struct FrontendMessageFormatter {
    let language: String

    /// Stands for a space of a value while the message's own are made one, which leaves names as given.
    private static let valueSpace = "\u{E000}"

    /// An argument without a value stays in the text as written. The message's spaces in a row become
    /// one, as in a browser: it can have one before a group and another inside it.
    func string(from message: String, values: [String: any CustomStringConvertible]) -> String {
        fill(message[...], values: values, count: nil)
            .replacingOccurrences(of: " {2,}", with: " ", options: .regularExpression)
            .replacingOccurrences(of: Self.valueSpace, with: " ")
    }

    /// The names of the arguments a message has, those inside its branches included.
    static func arguments(in message: String) -> Set<String> {
        arguments(in: message[...])
    }

    private static func arguments(in text: Substring) -> Set<String> {
        var names: Set<String> = []
        var rest = text
        while let brace = rest.firstIndex(of: "{"), let group = group(at: rest[brace...]) {
            let parts = group.split(separator: ",", maxSplits: 2)
            names.formUnion(parts.first.map { [trimmed($0)] } ?? [])
            if parts.count == 3 {
                branches(in: parts[2]).values.forEach { names.formUnion(arguments(in: $0)) }
            }
            rest = rest[group.endIndex...].dropFirst()
        }
        return names
    }

    /// `count` is what `#` stands for inside the branch of a plural.
    private func fill(
        _ text: Substring,
        values: [String: any CustomStringConvertible],
        count: String?
    ) -> String {
        var result = ""
        var rest = text
        while let character = rest.first {
            if character == "{", let group = Self.group(at: rest) {
                result += replacement(for: group, values: values, count: count) ?? "{\(group)}"
                rest = rest[group.endIndex...].dropFirst()
            } else {
                result += character == "#" ? count ?? "#" : String(character)
                rest = rest.dropFirst()
            }
        }
        return result
    }

    private func replacement(
        for group: Substring,
        values: [String: any CustomStringConvertible],
        count: String?
    ) -> String? {
        let parts = group.split(separator: ",", maxSplits: 2)
        guard let name = parts.first, let value = values[Self.trimmed(name)]?.description else { return nil }
        guard parts.count == 3 else { return value.replacingOccurrences(of: " ", with: Self.valueSpace) }

        let branches = Self.branches(in: parts[2])
        switch Self.trimmed(parts[1]) {
        case "plural":
            let category = Int(value).map { FrontendPluralCategory(count: $0, language: language).rawValue }
            let branch = branches["=\(value)"] ?? category.flatMap { branches[$0] } ?? branches["other"]
            return branch.map { fill($0, values: values, count: value) }
        case "select":
            return (branches[value] ?? branches["other"]).map { fill($0, values: values, count: count) }
        default:
            return nil
        }
    }

    /// What is between the brace the text starts with and the one that closes it.
    private static func group(at text: Substring) -> Substring? {
        var depth = 0
        for index in text.indices {
            switch text[index] {
            case "{": depth += 1
            case "}": depth -= 1
            default: continue
            }
            if depth == 0 { return text[text.index(after: text.startIndex) ..< index] }
        }
        return nil
    }

    private static func branches(in text: Substring) -> [String: Substring] {
        var branches: [String: Substring] = [:]
        var rest = text
        while let brace = rest.firstIndex(of: "{"), let group = group(at: rest[brace...]) {
            branches[trimmed(rest[..<brace])] = group
            rest = rest[group.endIndex...].dropFirst()
        }
        return branches
    }

    private static func trimmed(_ text: Substring) -> String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
