import Foundation

/// The `<style>` element's CSS, limited to what animated SVG exports contain: `#id` and `.class`
/// rules and `@keyframes`. Any other selector or at-rule throws, since applying it partially would
/// render something different from a browser.
struct SVGStyleSheet {
    typealias Declarations = [(property: String, value: String)]

    struct KeyframeBlock {
        var offsets: [Double]
        var declarations: Declarations
    }

    private(set) var idRules: [String: Declarations] = [:]
    private(set) var classRules: [String: Declarations] = [:]
    private(set) var keyframes: [String: [KeyframeBlock]] = [:]

    init() {}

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
                        idRules[String(selector.dropFirst()), default: []] += declarations
                    } else if selector.hasPrefix("."), Self.isSimpleName(selector.dropFirst()) {
                        classRules[String(selector.dropFirst()), default: []] += declarations
                    } else {
                        throw SVGParser.Error.unsupported("CSS selector \"\(selector)\"")
                    }
                }
            }
        }
    }

    /// Splits `a: b; c: d` into declarations, dropping `!important` (the subset has no cascade
    /// conflicts for it to resolve).
    static func declarations(in block: String) -> Declarations {
        block.split(separator: ";").compactMap { declaration in
            guard let colon = declaration.firstIndex(of: ":") else { return nil }
            let property = declaration[..<colon].trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            var value = declaration[declaration.index(after: colon)...]
                .trimmingCharacters(in: .whitespacesAndNewlines)
            if value.hasSuffix("!important") {
                value = value.dropLast("!important".count).trimmingCharacters(in: .whitespaces)
            }
            guard !property.isEmpty else { return nil }
            return (property, value)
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
            blocks.append(KeyframeBlock(
                offsets: offsets,
                declarations: declarations(in: String(remaining[remaining.index(after: open) ..< close]))
            ))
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
