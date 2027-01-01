#if os(watchOS)
import SwiftUI

/// A title and some text, which only have to be read.
struct WatchMessageCardView: View {
    @Environment(\.dashboardTheme) private var theme
    let title: String?
    let message: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if let title, !title.isEmpty {
                Text(title)
                    .font(.system(.headline, design: .rounded))
            }
            if let message, !message.isEmpty {
                ForEach(Array(WatchMarkdown.lines(of: message).enumerated()), id: \.offset) { _, line in
                    Text(line.text)
                        .font(line.isHeading ? .system(.headline, design: .rounded) : .footnote)
                }
            }
        }
        .foregroundStyle(theme.color(.primaryText))
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 4)
    }
}

#Preview {
    WatchMessageCardView(title: "Welcome", message: "Some **bold** text\n\n- and a list")
}
#endif
