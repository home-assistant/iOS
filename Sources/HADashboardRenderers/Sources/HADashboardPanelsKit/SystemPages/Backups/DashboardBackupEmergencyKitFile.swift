import Foundation
import HADashboardUIKit

/// Makes the file with the encryption key a user keeps somewhere safe (`downloadEmergencyKit`).
@MainActor
enum DashboardBackupEmergencyKitFile {
    /// The file, in the temporary folder, to share or save from there.
    static func make(
        key: String,
        isOldKey: Bool,
        host: some DashboardSystemPagesHost,
        words: BackupEmergencyKitWords,
        date: Date = Date()
    ) async throws -> URL {
        let locationName: String? = if case let .success(value) = await host.systemPages(.coreConfig) {
            CoreConfiguration(value: value).locationName
        } else {
            nil
        }
        let presenter = host.context.presenter
        let kit = await BackupEmergencyKit(
            key: key,
            locationName: locationName ?? "",
            serverURL: host.serverURL("/")?.absoluteString ?? "",
            date: presenter.dateTimeText(date),
            numericDate: presenter.numericDateTimeText(date),
            isOldKey: isOldKey
        )
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(kit.fileName)
        try kit.text(words).write(to: url, atomically: true, encoding: .utf8)
        return url
    }
}
