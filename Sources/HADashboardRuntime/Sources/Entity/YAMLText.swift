import Foundation

/// Writes a value as YAML, for the read-only view of an entity's state the frontend's details
/// have behind their "YAML mode" button.
///
/// It writes what a state is made of (mappings, lists, text, numbers, switches and nothing) in
/// block style, with text quoted only where YAML would otherwise read it as something else.
public enum YAMLText {
    /// - Parameter value: a mapping as an ordered list of pairs, so that the caller decides the
    ///   order its keys are written in.
    public static func text(_ pairs: [(key: String, value: Any?)]) -> String {
        lines(pairs, indent: 0).joined(separator: "\n")
    }

    private static func lines(_ pairs: [(key: String, value: Any?)], indent: Int) -> [String] {
        let pad = String(repeating: " ", count: indent)
        return pairs.flatMap { pair -> [String] in
            let key = scalar(pair.key)
            switch pair.value {
            case let mapping as [String: Any]:
                guard !mapping.isEmpty else { return ["\(pad)\(key): {}"] }
                return ["\(pad)\(key):"] + lines(sorted(mapping), indent: indent + 2)
            case let list as [Any]:
                guard !list.isEmpty else { return ["\(pad)\(key): []"] }
                return ["\(pad)\(key):"] + items(list, indent: indent + 2)
            default:
                return ["\(pad)\(key): \(scalar(pair.value))"]
            }
        }
    }

    private static func items(_ list: [Any], indent: Int) -> [String] {
        let pad = String(repeating: " ", count: indent)
        return list.flatMap { item -> [String] in
            switch item {
            case let mapping as [String: Any] where !mapping.isEmpty:
                // The first pair follows the dash; the others line up under it.
                var nested = lines(sorted(mapping), indent: indent + 2)
                nested[0] = "\(pad)- " + nested[0].dropFirst(indent + 2)
                return nested
            case let list as [Any] where !list.isEmpty:
                var nested = items(list, indent: indent + 2)
                nested[0] = "\(pad)- " + nested[0].dropFirst(indent + 2)
                return nested
            default:
                return ["\(pad)- \(scalar(item))"]
            }
        }
    }

    private static func sorted(_ mapping: [String: Any]) -> [(key: String, value: Any?)] {
        mapping.keys.sorted().map { ($0, mapping[$0]) }
    }

    /// Words YAML reads as a switch or as nothing, and so need quotes to stay text.
    private enum ReservedWord: String, CaseIterable {
        case null, `true`, `false`, yes, no, on, off
        case tilde = "~"
    }

    private static func scalar(_ value: Any?) -> String {
        switch value {
        case nil, is NSNull:
            return "null"
        case let number as NSNumber where CFGetTypeID(number) == CFBooleanGetTypeID():
            return number.boolValue ? "true" : "false"
        case let number as NSNumber:
            return number.stringValue
        case let text as String:
            return needsQuotes(text) ? quoted(text) : text
        case let mapping as [String: Any]:
            return mapping.isEmpty ? "{}" : quoted(String(describing: mapping))
        case let list as [Any]:
            return list.isEmpty ? "[]" : quoted(String(describing: list))
        case let other?:
            return quoted(String(describing: other))
        }
    }

    private static func needsQuotes(_ text: String) -> Bool {
        guard let first = text.first, let last = text.last else { return true }
        if ReservedWord(rawValue: text.lowercased()) != nil || Double(text) != nil {
            return true
        }
        if first.isWhitespace || last.isWhitespace || "-?:,[]{}#&*!|>'\"%@`".contains(first) {
            return true
        }
        return text.contains(": ") || text.contains(" #") || text.hasSuffix(":") || text.contains("\n")
    }

    private static func quoted(_ text: String) -> String {
        let escaped = text
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
            .replacingOccurrences(of: "\n", with: "\\n")
        return "\"\(escaped)\""
    }
}
