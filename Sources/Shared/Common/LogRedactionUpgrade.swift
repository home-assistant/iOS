import Foundation

/// Logs and client events written by a version that left in what this one takes out are removed
/// once, when the first version with a rule for it starts. Sanitizing them when they are exported
/// would cost every export, for files that are gone in a few days anyway.
enum LogRedactionUpgrade {
    /// Raised when a rule is added for something earlier versions wrote to a log or an event.
    static let version = 1
    static let versionKey = "logRedactionVersion"
    static let lockFileName = "log-redaction-upgrade.lock"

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
        guard isEnabled, let defaults else { return }
        // Every process of the app passes here before it opens its log, one at a time: none opens
        // a file another is about to remove.
        withLock(in: logsDirectory.deletingLastPathComponent()) {
            guard defaults.integer(forKey: versionKey) < version else { return }
            let fileManager = FileManager.default
            let logs = try? fileManager.contentsOfDirectory(at: logsDirectory, includingPropertiesForKeys: nil)
            let isListed = logs != nil || !fileManager.fileExists(atPath: logsDirectory.path)
            let left = ((logs ?? []) + [clientEventsFile]).filter { file in
                try? fileManager.removeItem(at: file)
                return fileManager.fileExists(atPath: file.path)
            }
            // Noted only once nothing of it is left: what could not be removed is tried again the
            // next time the app starts.
            if isListed, left.isEmpty {
                defaults.set(version, forKey: versionKey)
            }
        }
    }

    /// Holds a lock every process of the app can see while `work` runs. Without the lock the work
    /// is still done: a few lines lost from a log are the lesser harm.
    private static func withLock(in directory: URL, _ work: () -> Void) {
        let descriptor = open(directory.appendingPathComponent(lockFileName).path, O_CREAT | O_RDWR, 0o644)
        flock(descriptor, LOCK_EX)
        work()
        flock(descriptor, LOCK_UN)
        close(descriptor)
    }
}
