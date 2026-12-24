import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// The native home hosts the voice assistants' and Home Assistant Cloud's pages: what they read,
/// change and run goes to its server, and a conversation is started in the app's own Assist.
extension NativeHomeViewModel: DashboardVoiceHost {
    /// These pages are an administrator's, as every page of the server's settings is: nothing of
    /// theirs is sent for anybody else.
    func voice(_ request: VoiceServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        guard isAdmin else {
            return .failure(DashboardPanelError(message: nil))
        }
        return await serverClient.voice(request)
    }

    /// Signing in to Home Assistant Cloud, making an account or asking for a new password: an
    /// administrator's too. What was refused keeps the server's code, which the forms act on.
    func cloudAccount(_ request: VoiceServerRequest) async -> Result<HADashboardValue, VoiceServerError> {
        guard isAdmin else {
            return .failure(VoiceServerError())
        }
        return await serverClient.cloudAccount(request)
    }

    /// A pipeline's run, as it goes, or signing in to Cloud and out of it. Nobody but an
    /// administrator runs or follows one from these pages.
    func voiceEvents(_ subscription: VoiceServerSubscription) -> AsyncStream<HADashboardValue> {
        guard isAdmin else {
            return AsyncStream { $0.finish() }
        }
        return serverClient.voiceEvents(subscription)
    }

    /// Opens the app's own Assist on a pipeline, the preferred one when none is named. It waits to
    /// be talked to, as the frontend's dialog does when it is opened from the assistants' list.
    func startConversation(pipelineId: String?) {
        showAssist(pipelineId: pipelineId ?? "", startsListening: false)
    }
}
