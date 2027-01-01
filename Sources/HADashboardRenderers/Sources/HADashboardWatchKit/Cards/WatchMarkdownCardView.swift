#if os(watchOS)
import HADashboardKit
import SwiftUI

/// Text written in Markdown. A watch has no connection to have the server render a template on: what of
/// it can be worked out without one is shown.
struct WatchMarkdownCardView: View {
    @EnvironmentObject private var context: DashboardContext
    let card: HADashboardMarkdownCard

    var body: some View {
        let userName = context.hass.user?.name
        let text = card.hasTemplate ? card.pendingContent(userName: userName) : card.content
        if !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            WatchMessageCardView(title: card.title, message: text)
        }
    }
}

#Preview {
    WatchMarkdownCardView(card: HADashboardMarkdownCard(value: ["content": "Some **bold** text"]))
        .environmentObject(WatchDashboardPreviewFixtures.context)
}
#endif
