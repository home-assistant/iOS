import SwiftUI

/// Markdown text: the app's side of the frontend's `hui-markdown-card`.
///
/// The content is a template the server renders, and renders again whenever what it reads
/// changes. Until it has, a template shows nothing, as in the frontend, and text that renders to
/// itself shows as written. Where the server cannot render it, or there is no server (a preview),
/// the content shows as written with `{{ user }}` filled in.
struct DashboardMarkdownCardView: View {
    @EnvironmentObject private var context: DashboardContext

    let card: HADashboardMarkdownCard
    /// The card's whole configuration, which the template reads as `config`.
    let config: HADashboardValue

    @State private var template = DashboardTemplateState()
    /// The request ``template`` is the answer to, so that a card given another one does not show
    /// the last one's text.
    @State private var templateRequest: DashboardTemplateRequest?

    var body: some View {
        let userName = context.hass.user?.name
        let request = card.templateRequest(config: config, userName: userName)
        let current = templateRequest == request ? template : DashboardTemplateState()
        let content = current.rendered
            ?? context.renderedTemplates[request.cacheKey]
            ?? card.pendingContent(userName: userName)
        // Always there, even when the card is left out, so that it keeps following its template.
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            if !card.isHidden(rendered: current.rendered) {
                if let error = current.error {
                    HAAlertView(error.message, alertType: error.level.isWarning ? .warning : .error)
                }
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
        .task(id: request) {
            await render(request, userName: userName)
        }
    }

    /// Follows what the server renders the content to, until the card goes or its request changes.
    private func render(_ request: DashboardTemplateRequest, userName: String?) async {
        templateRequest = request
        template = DashboardTemplateState()
        for await result in context.renderTemplate(request) {
            template.apply(result)
            if let rendered = template.rendered {
                context.renderedTemplates[request.cacheKey] = rendered
            }
        }
        // Finished without a result: the server could not render it, so it is shown as written.
        if !Task.isCancelled, template.rendered == nil {
            template.apply(.rendered(card.unrenderedContent(userName: userName)))
        }
    }
}

#Preview {
    let welcome: HADashboardValue = ["type": "markdown", "content": "## Welcome {{ user }}", "text_only": true]
    let bold: HADashboardValue = ["type": "markdown", "content": "Some **bold** words in a card."]
    VStack {
        DashboardMarkdownCardView(card: HADashboardMarkdownCard(value: welcome), config: welcome)
        DashboardMarkdownCardView(card: HADashboardMarkdownCard(value: bold), config: bold)
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
