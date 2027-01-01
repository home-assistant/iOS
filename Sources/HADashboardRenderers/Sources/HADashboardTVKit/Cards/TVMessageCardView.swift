#if os(tvOS)
import SwiftUI

/// A card with a title and some text, which only has to be read.
struct TVMessageCardView: View {
    let title: String?
    let message: String?
    /// Leaves out the card's background.
    var isPlain = false

    var body: some View {
        if isPlain {
            text
                .onPage()
        } else {
            TVPanel { text }
        }
    }

    private var text: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let title, !title.isEmpty {
                TVCardText(text: title)
                    .font(.system(size: 33, weight: .semibold))
            }
            if let message, !message.isEmpty {
                TVMarkdownText(markdown: message)
            }
        }
    }
}

#Preview {
    TVMessageCardView(title: "Welcome", message: "Some **bold** text\n\n- and a list")
        .padding(80)
}
#endif
