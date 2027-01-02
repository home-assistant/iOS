#if !os(watchOS)
import GRDB
#if os(iOS)
import UIKit
#endif
import XCGLogger
import ZIPFoundation

public extension XCGLogger {
    var exportTitle: String {
        if Current.isMac {
            return L10n.Settings.Developer.ShowLogFiles.title
        } else {
            return L10n.Settings.Developer.ExportLogFiles.title
        }
    }

    #if os(iOS)
    func export(from source: UIViewController, sender: UIView, openURLHandler: (URL) -> Void) {
        Current.Log.verbose("Logs directory is: \(Shared.AppConstants.LogsDirectory)")
        guard let archiveURL = archiveURL() else { return }

        guard !Current.isMac else {
            // on Catalyst we can just open the directory to get to Finder
            openURLHandler(archiveURL)
            return
        }

        Current.Log.debug("Exporting logs as filename \(archiveURL.absoluteString)")
        let fileManager = FileManager.default

        let controller = UIActivityViewController(activityItems: [archiveURL], applicationActivities: nil)

        controller.completionWithItemsHandler = { type, completed, _, _ in
            let didCancelEntirely = type == nil && !completed
            let didCompleteEntirely = completed

            if didCancelEntirely || didCompleteEntirely {
                try? fileManager.removeItem(at: archiveURL)
            }
        }

        with(controller.popoverPresentationController) {
            $0?.sourceView = sender
        }

        source.present(controller, animated: true, completion: nil)
    }
    #endif

    func archiveURL() -> URL? {
        // Decided here and not in a default argument, which is compiled into the caller's module.
        archiveURL(sanitized: LogRedaction.isEnabled)
    }

    /// Builds the archive away from the calling thread: copying the database and zipping every log
    /// is too much for the main one.
    func makeArchive() async -> URL? {
        await Self.makeArchive { self.archiveURL() }
    }

    /// Runs `build` on a queue of its own and hands back what it built.
    internal static func makeArchive(building build: @escaping () -> URL?) async -> URL? {
        await withCheckedContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                continuation.resume(returning: build())
            }
        }
    }

    /// - Parameter sanitized: whether the database goes in as a copy with what is personal replaced.
    ///   The logs and the client events need none: they are written without it.
    func archiveURL(sanitized: Bool) -> URL? {
        Current.Log.verbose("Logs directory is: \(Shared.AppConstants.LogsDirectory)")

        guard !Current.isMac else {
            return Shared.AppConstants.LogsDirectory
        }

        let fileManager = FileManager.default

        let fileName = DateFormatter(
            // To the millisecond: two archives built in the same second must not be one file.
            withFormat: "yyyy-MM-dd'_'HH'.'mm'.'ss'.'SSSZ'.logs.zip'",
            locale: "en_US_POSIX"
        ).string(from: Date())

        Current.Log.debug("Exporting logs as filename \(fileName)")

        let archiveURL = fileManager.temporaryDirectory.appendingPathComponent(fileName, isDirectory: false)
        guard let archive = try? Archive(url: archiveURL, accessMode: .create, pathEncoding: nil) else {
            Current.Log.error("Failed to create archive at \(archiveURL.path)")
            return nil
        }

        // Where the sanitized copy of the database is written, until it is in the archive.
        let copies = fileManager.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try? fileManager.createDirectory(at: copies, withIntermediateDirectories: true)
        defer { try? fileManager.removeItem(at: copies) }

        do {
            // In case App config does not exist it can safely fail
            do {
                try archive.addEntry(
                    with: AppConstants.appGRDBFile.lastPathComponent,
                    fileURL: sanitized
                        ? LogExportSanitizer.sanitizedCopy(ofDatabase: Current.database(), in: copies)
                        : AppConstants.appGRDBFile
                )
            } catch {
                Current.Log
                    .info("No App config database file added to export logs, error: \(error.localizedDescription)")
            }

            // In case App Client Events does not exist it can safely fail
            do {
                try archive.addEntry(
                    with: AppConstants.clientEventsFile.lastPathComponent,
                    fileURL: AppConstants.clientEventsFile
                )
            } catch {
                Current.Log
                    .info("No Client Events file added to export logs, error: \(error.localizedDescription)")
            }

            for logFile in try fileManager.contentsOfDirectory(
                at: Shared.AppConstants.LogsDirectory,
                includingPropertiesForKeys: nil
            ) {
                try archive.addEntry(
                    with: logFile.lastPathComponent,
                    relativeTo: logFile.deletingLastPathComponent()
                )
            }
            return archiveURL
        } catch {
            Current.Log.error("Error getting logs URL: \(error.localizedDescription)")
            return nil
        }
    }
}
#endif
