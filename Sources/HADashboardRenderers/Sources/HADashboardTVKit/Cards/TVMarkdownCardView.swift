#if os(tvOS)
import SwiftUI

/// Text written in Markdown, with its templates rendered by the server.
struct TVMarkdownCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @State private var rendered: String?

    let card: HADashboardMarkdownCard
    /// The card's whole configuration, which its template can read.
    let config: HADashboardValue

    var body: some View {
        let userName = context.hass.user?.name
        let request = card.templateRequest(config: config, userName: userName)
        let text = rendered ?? context.renderedTemplates[request.cacheKey] ?? card.pendingContent(userName: userName)
        Group {
            if !card.isHidden(rendered: rendered) {
                TVMessageCardView(title: card.title, message: text, isPlain: card.isTextOnly)
            }
        }
        .task(id: request) {
            // Only text with something to work out is sent to the server.
            guard card.hasTemplate else {
                return
            }
            for await result in context.renderTemplate(request) {
                if case let .rendered(text, _) = result {
                    rendered = text
                    context.renderedTemplates[request.cacheKey] = text
                }
            }
            if !Task.isCancelled, rendered == nil {
                rendered = card.unrenderedContent(userName: userName)
            }
        }
    }
}

#Preview {
    TVMarkdownCardView(card: HADashboardMarkdownCard(value: ["content": "Some **bold** text"]), config: [:])
        .padding(80)
        .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
