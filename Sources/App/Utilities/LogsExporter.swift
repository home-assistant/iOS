import Foundation
import Shared

/// Hands the logs to the person: an archive for a share sheet, or the logs' folder in Finder on the
/// Mac. The archive is built away from the main thread, once, when it is asked for.
@MainActor
enum LogsExporter {
    /// - Returns: what the share sheet offers. `nil` on the Mac, where the folder was opened, and
    ///   when the archive could not be built.
    static func export() async -> ShareWrapper? {
        let url = await Current.Log.makeArchive()
        if let url, Current.isCatalyst {
            URLOpener.shared.open(url, options: [:], completionHandler: nil)
            return nil
        }
        return url.map { ShareWrapper(url: $0) }
    }
}
