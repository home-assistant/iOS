import HAKit
import SwiftUI

/// The details of a conversation agent: a chat with it. The app's side of the frontend's
/// `more-info-conversation`, whose `ha-assist-chat` talks to the agent's pipeline in text.
///
/// The chat is the host's (``SwiftUI/EnvironmentValues/dashboardAssistChat``); without one, the
/// agent's row and a button that opens Assist.
struct DashboardMoreInfoConversationView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardAssistChat) private var chat

    let entity: HAEntity
    let now: Date

    /// `ha-assist-chat { min-height: 400px }`.
    private static let minimumChatHeight: CGFloat = 400

    var body: some View {
        if let chat {
            chat(entity.entityId)
                .frame(maxWidth: .infinity, minHeight: Self.minimumChatHeight)
        } else {
            VStack(spacing: DesignSystem.Spaces.three) {
                DashboardMoreInfoStateView(entity: entity, now: now)
                Button {
                    context.perform(.assist)
                } label: {
                    Label {
                        Text(context.strings.conversationOpenAssist)
                    } icon: {
                        MaterialDesignIconsImage(icon: .commentProcessingOutlineIcon, size: 20)
                    }
                }
                .buttonStyle(.primaryButton)
            }
        }
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("light.ceiling") {
        DashboardMoreInfoConversationView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
