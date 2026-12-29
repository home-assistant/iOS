import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// The native home hosts the automation, script and scene editors, the traces and the blueprints:
/// what they read, change and follow goes to its server.
extension NativeHomeViewModel: DashboardAutomationsHost {
    /// These pages are an administrator's, as every page of the server's settings is: nothing of
    /// theirs is sent for anybody else.
    func automations(_ request: AutomationsServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        guard isAdmin else {
            return .failure(DashboardPanelError(message: nil))
        }
        return await serverClient.automations(request)
    }

    /// What an editor follows on the server. Nobody but an administrator follows anything.
    func automationsUpdates(_ subscription: AutomationsServerSubscription) -> AsyncStream<HADashboardValue> {
        guard isAdmin else {
            return AsyncStream { $0.finish() }
        }
        return serverClient.automationsUpdates(subscription)
    }

    var offersWebAutomationEditor: Bool {
        isAdmin
    }

    func webAutomationEditor(
        address: String,
        onMove: @escaping (String) -> Void,
        onUseNativeEditor: @escaping () -> Void
    ) -> some View {
        NativeHomeWebAutomationEditor(
            server: server,
            address: address,
            onMove: onMove,
            model: NativeHomeWebAutomationEditorModel(onUseNativeEditor: onUseNativeEditor)
        )
    }
}
