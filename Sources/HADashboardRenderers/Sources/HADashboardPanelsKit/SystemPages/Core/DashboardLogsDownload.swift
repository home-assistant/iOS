import HADashboardUIKit
import SwiftUI

/// Where a log is downloaded from: the server's path, signed so that it opens without the user's
/// token for a short while (`getSignedPath`, as the frontend does before `fileDownload`), as an
/// address of the server the app can open.
@MainActor
enum DashboardLogsDownload {
    static func url(
        of path: String,
        host: some DashboardSystemPagesHost
    ) async -> Result<URL, SystemPagesServerError> {
        switch await host.systemPages(.signPath(path, expires: nil)) {
        case let .success(value):
            guard let signed = value["path"]?.stringValue, let url = await host.serverURL(signed) else {
                return .failure(SystemPagesServerError())
            }
            return .success(url)
        case let .failure(error):
            return .failure(error)
        }
    }
}
