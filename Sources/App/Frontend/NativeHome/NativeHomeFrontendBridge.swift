import Shared
import UIKit

/// The native home's line to the web frontend it covers: where everything the native home does
/// not draw itself is opened, and how it knows the frontend has a dialog up.
@MainActor
final class NativeHomeFrontendBridge {
    /// The web frontend underneath. Set by whoever hosts the native home.
    weak var webViewController: WebViewController?
    /// Called when the frontend starts or stops having a dialog up, or one is expected.
    var onDialogChange: ((Bool) -> Void)?

    private let server: Server
    private var isDialogOpen = false {
        didSet {
            if isDialogOpen != oldValue {
                onDialogChange?(isDialogOpen)
            }
        }
    }

    /// Until when a dialog the native home asked the frontend for is waited for.
    private var expectedDialogDeadline: ContinuousClock.Instant?

    /// How often the frontend is asked whether it has a dialog up.
    private static let dialogPollInterval: Duration = .milliseconds(350)
    /// How long a dialog the native home asked for is given to appear before it is given up on.
    private static let dialogOpenTimeout: Duration = .seconds(3)

    init(server: Server) {
        self.server = server
    }

    /// Opens a path in the web frontend, which shows through as soon as the path leaves the
    /// dashboards the app draws.
    func open(path: String) {
        webViewController?.openSidebarPath(path)
    }

    /// Takes the page underneath out of the accessibility tree while the native home covers it.
    /// It shows the same dashboard, so VoiceOver would otherwise read every card twice.
    func setCovered(_ isCovered: Bool) {
        webViewController?.view.accessibilityElementsHidden = isCovered
    }

    // MARK: - Dialogs

    /// Follows the frontend's dialogs for as long as the task it is called from lives, which is
    /// for as long as the frontend is on a dashboard the app draws.
    ///
    /// A dialog can be opened from outside the native home too (the tab bar's search), and the
    /// frontend reports none of them but an entity's details, so it is asked.
    func watchDialogs() async {
        while !Task.isCancelled {
            let isOpen = await hasDialog()
            if isOpen {
                expectedDialogDeadline = nil
            }
            // A dialog the native home just asked for counts as open until it shows or times out.
            let isExpected = expectedDialogDeadline.map { $0 > ContinuousClock.now } ?? false
            isDialogOpen = isOpen || isExpected
            try? await Task.sleep(for: Self.dialogPollInterval)
        }
        isDialogOpen = false
    }

    private func hasDialog() async -> Bool {
        guard let webViewController else {
            return false
        }
        return await withCheckedContinuation { continuation in
            webViewController.evaluateJavaScript(WebViewJavascriptCommands.isFrontendDialogOpen) { result, _ in
                continuation.resume(returning: result as? Bool ?? false)
            }
        }
    }

    /// Steps aside at once for a dialog the native home is about to ask the frontend for, rather
    /// than when the next poll notices it.
    func expectDialog() {
        expectedDialogDeadline = ContinuousClock.now + Self.dialogOpenTimeout
        isDialogOpen = true
    }

    // MARK: - What the frontend does for the native home

    /// Opens the frontend's search.
    func showSearch() {
        guard let webViewController else {
            return
        }
        expectDialog()
        webViewController.webViewGestureHandler.handleGestureAction(.quickSearch)
    }

    func showAssist() {
        webViewController?.webViewExternalMessageHandler.showAssist(
            server: server,
            pipeline: "",
            autoStartRecording: false
        )
    }

    /// Opens the frontend's editor for the view of the home dashboard on screen. The editors are
    /// the frontend's dialogs, so the native home steps aside for them like for any other.
    func editHomePanel() {
        guard let webViewController else {
            return
        }
        expectDialog()
        webViewController.evaluateJavaScript(WebViewJavascriptCommands.editHomePanel) { [weak self] result, _ in
            guard result as? Bool != true else {
                return
            }
            Current.Log.error("Native home: the frontend's home editor could not be opened")
            Task { @MainActor [weak self] in
                self?.expectedDialogDeadline = nil
            }
        }
    }
}
