import Foundation

/// What the system's pages have the server sign a path for (`auth/sign_path`), so that the
/// browser can download it without the user's token for a short while: a backup, and the logs.
///
/// These are the only paths ``SystemPagesAppIntent`` has signed.
public enum SystemPagesDownload: String, CaseIterable, Sendable {
    /// `/api/backup/download/<backup id>?agent_id=<agent>[&password=<key>]`: the key decrypts the
    /// backup as it is downloaded.
    case backup
    /// `/api/error_log`
    case errorLog = "error_log"
    /// `/api/hassio/<provider>/logs[/boots/<boot>]?lines=<count>`
    case supervisorLog = "supervisor_log"

    /// What a backup's download starts with, its id following.
    static let backupPrefix = "/api/backup/download/"
    /// The queries of a backup's download, in the order the pages write them.
    static let agentQuery = "agent_id="
    static let passwordQuery = "&password="

    /// What a path downloads, or `nil` when it is none of the downloads the pages offer.
    public init?(path: String) {
        if Self.isBackup(path) {
            self = .backup
            return
        }
        switch SystemPagesEndpoint.match(path)?.endpoint {
        case .errorLog: self = .errorLog
        case .supervisorLog: self = .supervisorLog
        case .setState, .eventListeners, .uploadBackup, .deleteConfigEntry, nil: return nil
        }
    }

    private static func isBackup(_ path: String) -> Bool {
        guard path.hasPrefix(backupPrefix), !path.contains("#") else {
            return false
        }
        let parts = path.dropFirst(backupPrefix.count).split(
            separator: "?",
            maxSplits: 1,
            omittingEmptySubsequences: false
        )
        guard parts.count == 2, !parts[0].isEmpty, parts[0].allSatisfy(SystemPagesEndpoint.isSlugCharacter),
              parts[1].hasPrefix(agentQuery) else {
            return false
        }
        // The key is whatever follows `&password=`: it is the last of the query, and is the user's.
        let query = parts[1].dropFirst(agentQuery.count)
        let agent = query.range(of: passwordQuery).map { query[..<$0.lowerBound] } ?? query
        let key = query.range(of: passwordQuery).map { query[$0.upperBound...] }
        return !agent.isEmpty && agent.allSatisfy(isAgentCharacter) && key?.isEmpty != true
    }

    /// An agent is `<domain>.<name>`: `backup.local`, `hassio.local`, `cloud.cloud`.
    private static func isAgentCharacter(_ character: Character) -> Bool {
        SystemPagesEndpoint.isSlugCharacter(character) || character == "."
    }
}
