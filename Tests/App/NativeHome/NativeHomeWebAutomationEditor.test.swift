@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// The web editor opens on the automation's own page, and says what is wrong over it.
@MainActor
@Suite(.sharedState)
struct NativeHomeWebAutomationEditorTests {
    @Test func theWebViewOpensOnTheAutomation() async throws {
        let viewModel = NativeHomeViewModel(server: .fake())
        var moves: [String] = []
        let editor = viewModel.webAutomationEditor(
            address: "/config/automation/edit/1700000000001",
            onMove: { moves.append($0) },
            onUseNativeEditor: {}
        )

        try await withHosted(editor) { root in
            let controller = try #require(webViewController(in: root))
            #expect(controller.presentedPath == "/config/automation/edit/1700000000001")
            controller.onPresentedPathChange?("/config/automation/dashboard")
            #expect(moves.last == "/config/automation/dashboard")
        }
    }

    @Test func whatIsWrongAndTheQuestionShowOverIt() async throws {
        let overlayState = WebFrontendOverlayState()
        overlayState.emptyState = WebFrontendOverlayState.EmptyStateContent(
            style: .disconnected,
            server: .fake(),
            showsErrorDetailsButton: false,
            availableReauthURLTypes: [],
            retryAction: {},
            settingsAction: {},
            errorDetailsAction: {},
            reauthAction: { _ in },
            certificateAction: {},
            dismissAction: {}
        )
        overlayState.showsNoActiveURL = true
        let model = NativeHomeWebAutomationEditorModel(onUseNativeEditor: {})
        let editor = NativeHomeWebAutomationEditor(
            server: .fake(),
            address: "/config/automation/edit/new",
            onMove: { _ in },
            model: model,
            overlayState: overlayState
        )

        try await withHosted(editor) { root in
            #expect(model.controller != nil)
            model.asksToDiscard = true
            var question: UIAlertController?
            await waitUntil {
                question = root.presentedViewController as? UIAlertController
                return question != nil
            }
            let titles = try #require(question).actions.map(\.title)
            #expect(titles.contains(L10n.NativeHome.Automations.Editor.discard))
        }
    }

    @Test func itStaysBelowTheStatusBarWhereTheFrontendDoes() async throws {
        let overlayState = WebFrontendOverlayState()
        let editor = NativeHomeWebAutomationEditor(
            server: .fake(),
            address: "/config/automation/edit/new",
            onMove: { _ in },
            model: NativeHomeWebAutomationEditorModel(onUseNativeEditor: {}),
            overlayState: overlayState
        )

        try await withHosted(editor) { root in
            root.additionalSafeAreaInsets.top = 50
            let controller = try #require(webViewController(in: root))
            // The web view publishes a colour of its own a moment later, which depends on the device.
            controller.overlayState = nil
            let web = try #require(controller.view)
            let top = { web.convert(web.bounds, to: root.view).minY }
            let safeTop = { root.view.safeAreaInsets.top }

            overlayState.statusBarColor = .red
            await waitUntil { top() == safeTop() && top() >= 50 }
            #expect(top() == safeTop())

            overlayState.statusBarColor = nil
            await waitUntil { top() == 0 }
            #expect(top() == 0)
        }
    }

    /// Before the page has loaded: the strip behind the status bar and the handle over the web view.
    @Test func theEditorLooksRightInLightAndDark() {
        let overlayState = WebFrontendOverlayState()
        overlayState.statusBarColor = .systemTeal
        assertLightDarkSnapshots(of: NativeHomeWebAutomationEditor(
            server: .fake(),
            address: "/config/automation/edit/new",
            onMove: { _ in },
            model: NativeHomeWebAutomationEditorModel(onUseNativeEditor: {}),
            overlayState: overlayState
        ))
    }

    /// Waits by the clock, not by a number of turns, as a busy machine takes its time.
    private func waitUntil(timeout: TimeInterval = 10, _ condition: () -> Bool) async {
        let deadline = Date(timeIntervalSinceNow: timeout)
        while !condition(), Date() < deadline {
            try? await Task.sleep(for: .milliseconds(10))
        }
    }

    private func withHosted(
        _ view: some View,
        _ body: (UIViewController) async throws -> Void
    ) async throws {
        let root = UIHostingController(rootView: view)
        // Of the app's own scene, as SwiftUI does not keep a window outside of one up to date.
        let scene = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.rootViewController = root
        window.isHidden = false
        defer {
            root.dismiss(animated: false)
            window.isHidden = true
            window.rootViewController = nil
        }
        root.view.layoutIfNeeded()
        try await body(root)
    }

    private func webViewController(in controller: UIViewController) -> WebViewController? {
        if let found = controller as? WebViewController {
            return found
        }
        return controller.children.lazy.compactMap { webViewController(in: $0) }.first
    }
}
