import HADashboardUIKit
import SwiftUI

/// What the registry editors and the device, entity, helper and integration dialogs need from the
/// app beyond what every page does: the server's answer to what they read and change.
@MainActor
public protocol DashboardRegistriesHost: DashboardPanelsHost {
    /// Reads what the editors show, or asks the server for the change they make: the server's
    /// answer (`null` for a request that answers nothing), or what it said went wrong.
    ///
    /// A request says how it is sent (``RegistriesServerRequest/command`` over the WebSocket, else
    /// ``RegistriesServerRequest/method`` and ``RegistriesServerRequest/path`` over REST) and with
    /// what. The host only sends one that ``RegistriesServerRequest/isAdminOnly`` for an
    /// administrator, and never sends one that ``RegistriesServerRequest/changesServer`` twice.
    func registries(_ request: RegistriesServerRequest) async -> Result<HADashboardValue, DashboardPanelError>
}

extension DashboardRegistriesHost {
    /// Asks for a change and says what went wrong: `nil` once the server did it, else its words
    /// (empty when it gave none).
    func registriesError(_ request: RegistriesServerRequest) async -> String? {
        switch await registries(request) {
        case .success: nil
        case let .failure(error): error.message ?? ""
        }
    }

    /// Sends the area editor's form and says what went wrong, as ``registriesError(_:)`` does. The
    /// server names a new area itself, and `onCreated` is told that name.
    func saveArea(
        _ data: [String: HADashboardValue],
        areaId: String?,
        original: [String: HADashboardValue],
        onCreated: (String) -> Void
    ) async -> String? {
        switch await registries(RegistriesAreaEditor.request(data, areaId: areaId, original: original)) {
        case let .success(answer):
            if areaId == nil, let created = answer["area_id"]?.stringValue {
                onCreated(created)
            }
            return nil
        case let .failure(error):
            return error.message ?? ""
        }
    }
}
