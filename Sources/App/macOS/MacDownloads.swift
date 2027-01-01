#if os(macOS)
import AppKit
import Shared
import WebKit

/// Saves what a page downloads in the user's Downloads folder, and shows it in Finder once it is there.
@MainActor
final class MacDownloads: NSObject, WKDownloadDelegate {
    private let folder: URL
    private let reveal: @MainActor (URL) -> Void
    private let fail: @MainActor (Error) -> Void
    private var destinations: [ObjectIdentifier: URL] = [:]

    init(
        folder: URL = AppConstants.DownloadsDirectory,
        reveal: @escaping @MainActor (URL) -> Void = { NSWorkspace.shared.activateFileViewerSelecting([$0]) },
        fail: @escaping @MainActor (Error) -> Void = MacDownloads.showFailure
    ) {
        self.folder = folder
        self.reveal = reveal
        self.fail = fail
    }

    /// Whether a response is a file to save rather than a page to show.
    static func isDownload(_ response: URLResponse, canShow: Bool) -> Bool {
        let disposition = (response as? HTTPURLResponse)?.value(forHTTPHeaderField: "Content-Disposition") ?? ""
        return !canShow || disposition.lowercased().hasPrefix("attachment")
    }

    func download(
        _ download: WKDownload,
        decideDestinationUsing response: URLResponse,
        suggestedFilename: String
    ) async -> URL? {
        if let status = (response as? HTTPURLResponse)?.statusCode, status >= 400 {
            // What comes back is the server's page about the error, not the file.
            report(URLError(.badServerResponse, userInfo: [
                NSLocalizedDescriptionKey: HTTPURLResponse.localizedString(forStatusCode: status),
            ]))
            return nil
        }
        let destination = Self.freeURL(for: suggestedFilename, in: folder)
        destinations[ObjectIdentifier(download)] = destination
        return destination
    }

    func downloadDidFinish(_ download: WKDownload) {
        guard let url = destinations.removeValue(forKey: ObjectIdentifier(download)) else { return }
        reveal(url)
    }

    func download(_ download: WKDownload, didFailWithError error: Error, resumeData: Data?) {
        // One without a destination was turned down above, and reported there.
        guard destinations.removeValue(forKey: ObjectIdentifier(download)) != nil else { return }
        report(error)
    }

    private func report(_ error: Error) {
        Current.Log.error("Failed to download a file: \(error.localizedDescription)")
        fail(error)
    }

    /// The file's name, numbered as Safari does when there is one already. WebKit fails a download to a file
    /// that exists.
    static func freeURL(for suggestedName: String, in folder: URL) -> URL {
        let name = (suggestedName as NSString).lastPathComponent
        let base = (name as NSString).deletingPathExtension
        let pathExtension = (name as NSString).pathExtension
        var url = folder.appendingPathComponent(name)
        var number = 2
        while FileManager.default.fileExists(atPath: url.path) {
            let numbered = "\(base)-\(number)"
            url = folder.appendingPathComponent(pathExtension.isEmpty ? numbered : "\(numbered).\(pathExtension)")
            number += 1
        }
        return url
    }

    private static func showFailure(_ error: Error) {
        let alert = NSAlert()
        alert.alertStyle = .warning
        alert.messageText = L10n.DownloadManager.Failed.title(error.localizedDescription)
        alert.runModal()
    }
}
#endif
