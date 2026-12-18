import SwiftUI

/// Markdown text: the app's side of the frontend's `hui-markdown-card`.
///
/// The frontend renders the content as a template on the server. The only template the home
/// dashboard writes is `{{ user }}`, which is filled in here; anything else is shown as written.
struct DashboardMarkdownCardView: View {
    @EnvironmentObject private var context: DashboardContext

    let card: HADashboardMarkdownCard

    var body: some View {
        let content = card.content.replacingOccurrences(of: "{{ user }}", with: context.hass.user?.name ?? "")
        Group {
            if card.isTextOnly {
                HAMarkdownText(content)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                HAMarkdownCard(title: card.title, content: content)
            }
        }
        // Only a card that is given something to do takes a tap: left alone, its links take theirs.
        .modify { view in
            if card.tapAction?.isActionable == true {
                view
                    .contentShape(Rectangle())
                    .onTapGesture { context.run(card.tapAction, doubleTap: card.doubleTapAction) }
                    .accessibilityAddTraits(.isButton)
            } else {
                view
            }
        }
        .haHoldAction(context.hold(card.holdAction))
    }
}

#Preview {
    VStack {
        DashboardMarkdownCardView(card: HADashboardMarkdownCard(value: [
            "content": "## Welcome {{ user }}",
            "text_only": true,
        ]))
        DashboardMarkdownCardView(card: HADashboardMarkdownCard(value: ["content": "Some **bold** words in a card."]))
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
