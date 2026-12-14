import Foundation

/// The `<style>` element's CSS, limited to what animated SVG exports contain: `#id` and `.class`
/// rules and `@keyframes`. Any other selector or at-rule throws, since applying it partially would
/// render something different from a browser.
struct SVGStyleSheet {
    struct Declaration: Equatable {
        var property: String
        var value: String
        var isImportant: Bool
    }

    typealias Declarations = [Declaration]

    enum Selector: Equatable {
        case id(String)
        case className(String)
    }

    struct Rule {
        var selector: Selector
        var declarations: Declarations
    }

    struct KeyframeBlock {
        var offsets: [Double]
        var declarations: Declarations
    }

    /// Rules in source order, one per selector of a selector list.
    private(set) var rules: [Rule] = []
    private(set) var keyframes: [String: [KeyframeBlock]] = [:]

    init() {}

    /// The declarations of the rules matching an element, in cascade order: `.class` rules, then the
    /// more specific `#id` rules, each in source order, so a later declaration wins.
    func declarations(id: String?, classNames: [String]) -> Declarations {
        let classRules = rules.filter { rule in
            guard case let .className(name) = rule.selector else { return false }
            return classNames.contains(name)
        }
        let idRules = rules.filter { $0.selector == .id(id ?? "") && id != nil }
        return (classRules + idRules).flatMap(\.declarations)
    }

    mutating func append(css: String) throws {
        var remaining = Substring(Self.removingComments(css))
        while true {
            remaining = remaining.drop(while: \.isWhitespace)
            guard !remaining.isEmpty else { break }
            guard let open = remaining.firstIndex(of: "{") else {
                throw SVGParser.Error.invalid("CSS rule without a block: \(remaining.prefix(40))")
            }
            let prelude = remaining[..<open].trimmingCharacters(in: .whitespacesAndNewlines)
            let blockEnd = try Self.matchingBrace(in: remaining, openingAt: open)
            let body = remaining[remaining.index(after: open) ..< blockEnd]
            remaining = remaining[remaining.index(after: blockEnd)...]

            if prelude.hasPrefix("@keyframes ") || prelude.hasPrefix("@-webkit-keyframes ") {
                let name = String(prelude.split(separator: " ", maxSplits: 1)[1])
                    .trimmingCharacters(in: .whitespaces)
                keyframes[name] = try Self.keyframeBlocks(in: body)
            } else if prelude.hasPrefix("@") {
                throw SVGParser.Error.unsupported("CSS at-rule \(prelude)")
            } else {
                let declarations = Self.declarations(in: String(body))
                for selector in prelude.split(separator: ",") {
                    let selector = selector.trimmingCharacters(in: .whitespacesAndNewlines)
                    if selector.hasPrefix("#"), Self.isSimpleName(selector.dropFirst()) {
                        rules.append(Rule(selector: .id(String(selector.dropFirst())), declarations: declarations))
                    } else if selector.hasPrefix("."), Self.isSimpleName(selector.dropFirst()) {
                        rules.append(Rule(
                            selector: .className(String(selector.dropFirst())),
                            declarations: declarations
                        ))
                    } else {
                        throw SVGParser.Error.unsupported("CSS selector \"\(selector)\"")
                    }
                }
            }
        }
    }

    /// Splits `a: b; c: d` into declarations, noting which are `!important`.
    static func declarations(in block: String) -> Declarations {
        block.split(separator: ";").compactMap { declaration in
            guard let colon = declaration.firstIndex(of: ":") else { return nil }
            let property = declaration[..<colon].trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            var value = declaration[declaration.index(after: colon)...]
                .trimmingCharacters(in: .whitespacesAndNewlines)
            let isImportant = value.hasSuffix("!important")
            if isImportant {
                value = value.dropLast("!important".count).trimmingCharacters(in: .whitespaces)
            }
            guard !property.isEmpty else { return nil }
            return Declaration(property: property, value: value, isImportant: isImportant)
        }
    }

    private static func keyframeBlocks(in body: Substring) throws -> [KeyframeBlock] {
        var blocks: [KeyframeBlock] = []
        var remaining = body
        while true {
            remaining = remaining.drop(while: \.isWhitespace)
            guard !remaining.isEmpty else { break }
            guard let open = remaining.firstIndex(of: "{"),
                  let close = remaining[open...].firstIndex(of: "}") else {
                throw SVGParser.Error.invalid("malformed @keyframes block")
            }
            let selectors = String(remaining[..<open]).split(separator: ",")
            let offsets = try selectors.map { rawSelector -> Double in
                let selector = String(rawSelector).trimmingCharacters(in: .whitespacesAndNewlines)
                switch selector {
                case "from": return 0
                case "to": return 1
                default:
                    guard selector.hasSuffix("%"), let percent = Double(selector.dropLast()) else {
                        throw SVGParser.Error.invalid("keyframe selector \"\(selector)\"")
                    }
                    return percent / 100
                }
            }
            // CSS ignores `!important` declarations inside keyframes.
            let declarations = declarations(in: String(remaining[remaining.index(after: open) ..< close]))
            blocks.append(KeyframeBlock(offsets: offsets, declarations: declarations.filter { !$0.isImportant }))
            remaining = remaining[remaining.index(after: close)...]
        }
        return blocks
    }

    private static func matchingBrace(in text: Substring, openingAt open: Substring.Index) throws -> Substring.Index {
        var depth = 0
        var index = open
        while index < text.endIndex {
            switch text[index] {
            case "{": depth += 1
            case "}":
                depth -= 1
                if depth == 0 {
                    return index
                }
            default: break
            }
            index = text.index(after: index)
        }
        throw SVGParser.Error.invalid("unbalanced braces in CSS")
    }

    private static func isSimpleName(_ name: Substring) -> Bool {
        !name.isEmpty && name.allSatisfy { $0.isLetter || $0.isNumber || $0 == "-" || $0 == "_" }
    }

    private static func removingComments(_ css: String) -> String {
        var result = ""
        var remaining = Substring(css)
        while let start = remaining.range(of: "/*") {
            result += remaining[..<start.lowerBound]
            guard let end = remaining[start.upperBound...].range(of: "*/") else {
                return result
            }
            remaining = remaining[end.upperBound...]
        }
        return result + remaining
    }
}
