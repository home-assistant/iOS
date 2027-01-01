import SwiftUI

private struct DashboardAssistChatKey: EnvironmentKey {
    static let defaultValue: ((String) -> AnyView)? = nil
}

public extension EnvironmentValues {
    /// What holds a conversation with an Assist pipeline, for a conversation agent's details:
    /// given the agent's entity id, which the frontend asks the pipeline of, it hands back the
    /// chat, as the frontend's `ha-assist-chat` is in `more-info-conversation`.
    ///
    /// Assist is the app's own screen, so whoever hosts the dashboard brings it. `nil` where
    /// nobody did, and the details offer to open Assist instead.
    var dashboardAssistChat: ((String) -> AnyView)? {
        get { self[DashboardAssistChatKey.self] }
        set { self[DashboardAssistChatKey.self] = newValue }
    }
}
