#if os(tvOS)
import SwiftUI

/// Markdown as text: headings, emphasis and lists, line by line. Pictures and tables are left out.
struct TVMarkdownText: View {
    let markdown: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                Text(line.text)
                    .font(.system(size: line.isHeading ? 33 : 27, weight: line.isHeading ? .semibold : .regular))
            }
        }
        .foregroundStyle(theme.color(.primaryText))
    }

    @Environment(\.dashboardTheme) private var theme

    private var lines: [(text: AttributedString, isHeading: Bool)] {
        markdown.split(separator: "\n").map { Self.line(String($0)) }.filter { !$0.text.characters.isEmpty }
    }

    /// One line of Markdown, its marks turned into what they stand for.
    static func line(_ line: String) -> (text: AttributedString, isHeading: Bool) {
        // The frontend's own elements in it (`<ha-icon>`, `<ha-alert>`) are taken out, what they hold
        // is kept.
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
        return (attributed, isHeading)
    }
}

#Preview {
    TVMarkdownText(markdown: "# Title\nSome **bold** text\n- One\n- Two")
}
#endif
