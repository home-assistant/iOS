@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit
import WebKit

/// The download sheet the frontend opens for a file: the view model a `WKDownload` reports into,
/// the file it leaves behind and the sheet's progress, finished and failed states.
@MainActor
struct DownloadManagerViewModelTests {
    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(10)
        while !condition(), Date() < deadline {
            try? await Task.sleep(for: .milliseconds(10))
        }
        return condition()
    }

    private func render(_ viewModel: DownloadManagerViewModel) {
        guard #available(iOS 17.0, *) else { return }
        let controller = UIHostingController(rootView: DownloadManagerView(viewModel: viewModel))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = controller
        window.isHidden = false
        controller.view.setNeedsLayout()
        controller.view.layoutIfNeeded()
        window.isHidden = true
        window.rootViewController = nil
    }

    @Test func deletingWithoutAFileDoesNothing() {
        let viewModel = DownloadManagerViewModel()
        viewModel.deleteFile()
        viewModel.cancelDownload()
        #expect(viewModel.lastURLCreated == nil)
    }

    @Test func deletingRemovesTheDownloadedFile() throws {
        let viewModel = DownloadManagerViewModel()
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("download-\(UUID().uuidString).txt")
        try Data("hello".utf8).write(to: url)
        viewModel.lastURLCreated = url

        viewModel.deleteFile()
        #expect(!FileManager.default.fileExists(atPath: url.path))

        // A second delete finds nothing to remove and only logs it.
        viewModel.deleteFile()
    }

    @Test func aDownloadReportsItsFileAndFinishes() async throws {
        let viewModel = DownloadManagerViewModel()
        let webView = WKWebView(frame: .zero)
        let url = try #require(URL(string: "data:text/plain;base64,aGVsbG8gd29ybGQ="))

        let download = await webView.startDownload(using: URLRequest(url: url))
        download.delegate = viewModel

        let expectation1 = await waitUntil { viewModel.finished || viewModel.failed }
        #expect(expectation1)
        #expect(viewModel.finished != viewModel.failed)
        if viewModel.finished {
            #expect(!viewModel.fileName.isEmpty)
            #expect(viewModel.lastURLCreated != nil)
        } else {
            #expect(!viewModel.errorMessage.isEmpty)
        }
        viewModel.cancelDownload()
        viewModel.deleteFile()
    }

    /// Shows a view in the host's own scene and returns its window once the view has appeared.
    private func show(_ view: some View) async -> UIWindow {
        var hasAppeared = false
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.windowScene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        window.rootViewController = UIHostingController(rootView: view.onAppear { hasAppeared = true })
        window.isHidden = false
        let didAppear = await waitUntil { hasAppeared }
        #expect(didAppear)
        return window
    }

    @Test(.sharedState) func aFinishedDownloadOpensTheDownloadsFolderOnAMac() async {
        guard #available(iOS 17.0, *) else { return }
        Current.isMac = true
        let previousOpener = URLOpener.shared
        let opener = MockURLOpener()
        URLOpener.shared = opener
        defer { URLOpener.shared = previousOpener }
        let viewModel = DownloadManagerViewModel()
        let window = await show(DownloadManagerView(viewModel: viewModel))

        viewModel.finished = true

        let didOpen = await waitUntil { !opener.openedURLs.isEmpty }
        #expect(didOpen)
        #expect(opener.openedURLs.map(\.url) == [AppConstants.DownloadsDirectory])
        window.isHidden = true
    }

    /// The downloads folder of a Mac is the user's to look after; elsewhere the file was only there to share.
    @Test(.sharedState, arguments: [true, false])
    func closingTheSheetKeepsTheFileOnlyOnAMac(isMac: Bool) async throws {
        guard #available(iOS 17.0, *) else { return }
        Current.isMac = isMac
        let viewModel = DownloadManagerViewModel()
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("download-\(UUID().uuidString).txt")
        try Data("hello".utf8).write(to: url)
        defer { try? FileManager.default.removeItem(at: url) }
        viewModel.lastURLCreated = url

        var hasDisappeared = false
        let window = await show(DownloadManagerView(viewModel: viewModel).onDisappear { hasDisappeared = true })
        window.rootViewController = UIViewController()
        let didDisappear = await waitUntil { hasDisappeared }
        #expect(didDisappear)
        window.isHidden = true

        if isMac {
            #expect(FileManager.default.fileExists(atPath: url.path))
        } else {
            let wasDeleted = await waitUntil { !FileManager.default.fileExists(atPath: url.path) }
            #expect(wasDeleted)
        }
    }

    @Test func rendersTheProgressFinishedAndFailedStates() throws {
        let inProgress = DownloadManagerViewModel()
        inProgress.fileName = "report.pdf"
        inProgress.progress = "1 MB"
        render(inProgress)

        let finished = DownloadManagerViewModel()
        finished.fileName = "report.pdf"
        finished.finished = true
        finished.lastURLCreated = FileManager.default.temporaryDirectory.appendingPathComponent("missing.pdf")
        render(finished)

        let finishedWithoutFile = DownloadManagerViewModel()
        finishedWithoutFile.finished = true
        render(finishedWithoutFile)

        let failed = DownloadManagerViewModel()
        failed.failed = true
        failed.errorMessage = "Download failed"
        render(failed)
    }
}
