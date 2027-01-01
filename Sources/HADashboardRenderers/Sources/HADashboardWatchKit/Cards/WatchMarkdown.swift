#if os(watchOS)
import Foundation

/// Reads Markdown as lines of text: headings, emphasis and lists. Pictures and tables are left out.
enum WatchMarkdown {
    struct Line {
        let text: AttributedString
        let isHeading: Bool
    }

    static func lines(of markdown: String) -> [Line] {
        markdown.split(separator: "\n").map { line(String($0)) }.filter { !$0.text.characters.isEmpty }
    }

    private static func line(_ line: String) -> Line {
        // The frontend's own elements in it (`<ha-icon>`, `<ha-alert>`) are taken out, what they hold is kept.
        var text = line.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
            .trimmingCharacters(in: .whitespaces)
        let isHeading = text.hasPrefix("#")
        if isHeading {
            text = text.drop { $0 == "#" }.trimmingCharacters(in: .whitespaces)
        } else if let marker = ["- ", "* ", "+ "].first(where: text.hasPrefix) {
            text = "• " + text.dropFirst(marker.count)
        }
        let options = AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        let attributed = (try? AttributedString(markdown: text, options: options)) ?? AttributedString(text)
        return Line(text: attributed, isHeading: isHeading)
    }
}
#endif
