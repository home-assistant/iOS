import HADashboardUIKit
import SwiftUI

/// Makes the address diagnostics are downloaded from, as the frontend's `_signUrl` does: the
/// server signs the path (`auth/sign_path`), and the signed path is opened on the server.
@MainActor
enum RegistriesDiagnosticsDownload {
    /// `nil` when the server would not sign the path, or its address is not known.
    static func url(
        of path: String,
        send: (RegistriesServerRequest) async -> Result<HADashboardValue, DashboardPanelError>,
        serverURL: (String) async -> URL?
    ) async -> URL? {
        guard case let .success(answer) = await send(.signPath(path: path)),
              let signed = RegistriesDiagnosticsHandler.signedPath(from: answer) else {
            return nil
        }
        return await serverURL(signed)
    }

    static func url(of path: String, host: some DashboardRegistriesHost) async -> URL? {
        await url(of: path, send: { await host.registries($0) }, serverURL: { await host.serverURL($0) })
    }
}
