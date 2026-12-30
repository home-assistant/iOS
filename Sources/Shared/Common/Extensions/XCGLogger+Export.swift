#if os(iOS)
import GRDB
import UIKit
import XCGLogger
import ZIPFoundation

public extension XCGLogger {
    var exportTitle: String {
        if Current.isCatalyst {
            return L10n.Settings.Developer.ShowLogFiles.title
        } else {
            return L10n.Settings.Developer.ExportLogFiles.title
        }
    }

    func export(from source: UIViewController, sender: UIView, openURLHandler: (URL) -> Void) {
        Current.Log.verbose("Logs directory is: \(Shared.AppConstants.LogsDirectory)")
        guard let archiveURL = archiveURL() else { return }

        guard !Current.isCatalyst else {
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

    func archiveURL() -> URL? {
        // Decided here and not in a default argument, which is compiled into the caller's module.
        archiveURL(sanitized: LogRedaction.isEnabled)
    }

    /// - Parameter sanitized: whether the database and the client events go in as copies with what
    ///   is personal replaced, as the logs' own lines are written.
    func archiveURL(sanitized: Bool) -> URL? {
        Current.Log.verbose("Logs directory is: \(Shared.AppConstants.LogsDirectory)")

        guard !Current.isCatalyst else {
            return Shared.AppConstants.LogsDirectory
        }

        let fileManager = FileManager.default

        let fileName = DateFormatter(
            withFormat: "yyyy-MM-dd'_'HH'.'mm'.'ssZ'.logs.zip'",
            locale: "en_US_POSIX"
        ).string(from: Date())

        Current.Log.debug("Exporting logs as filename \(fileName)")

        let archiveURL = fileManager.temporaryDirectory.appendingPathComponent(fileName, isDirectory: false)
        guard let archive = try? Archive(url: archiveURL, accessMode: .create, pathEncoding: nil) else {
            Current.Log.error("Failed to create archive at \(archiveURL.path)")
            return nil
        }

        // Where the sanitized copies are written, until they are in the archive.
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
                    fileURL: sanitized
                        ? LogExportSanitizer.sanitizedCopy(ofClientEvents: AppConstants.clientEventsFile, in: copies)
                        : AppConstants.clientEventsFile
                )
            } catch {
                Current.Log
                    .info("No Client Events file added to export logs, error: \(error.localizedDescription)")
            }

            for logFile in try fileManager.contentsOfDirectory(
                at: Shared.AppConstants.LogsDirectory,
                includingPropertiesForKeys: nil
            ) {
                // A log is text; what the watch sent over is an archive of its own.
                try archive.addEntry(
                    with: logFile.lastPathComponent,
                    fileURL: sanitized && logFile.pathExtension == "txt"
                        ? LogExportSanitizer.sanitizedCopy(ofLog: logFile, in: copies)
                        : logFile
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
