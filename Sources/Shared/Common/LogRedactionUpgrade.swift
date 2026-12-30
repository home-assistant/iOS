import Foundation

/// Logs and client events written by a version that left in what this one takes out are removed
/// once, when the first version with a rule for it starts. Sanitizing them when they are exported
/// would cost every export, for files that are gone in a few days anyway.
enum LogRedactionUpgrade {
    /// Raised when a rule is added for something earlier versions wrote to a log or an event.
    static let version = 1
    static let versionKey = "logRedactionVersion"

    /// - Parameters:
    ///   - isEnabled: whether logs are redacted. Where they are not, nothing is removed.
    ///   - defaults: where the version the files were last written for is kept, for every process
    ///     of the app.
    static func removeEarlierDiagnostics(
        isEnabled: Bool,
        defaults: UserDefaults?,
        logsDirectory: URL,
        clientEventsFile: URL
    ) {
        guard isEnabled, let defaults, defaults.integer(forKey: versionKey) < version else { return }
        // Noted first: another process of the app starting now has less time to do the same, and
        // to take the file this one is about to open.
        defaults.set(version, forKey: versionKey)
        let fileManager = FileManager.default
        let logs = (try? fileManager.contentsOfDirectory(at: logsDirectory, includingPropertiesForKeys: nil)) ?? []
        for file in logs + [clientEventsFile] {
            try? fileManager.removeItem(at: file)
        }
    }
}
