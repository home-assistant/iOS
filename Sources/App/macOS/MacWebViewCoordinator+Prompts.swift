#if os(macOS)
import AppKit
import Shared
import WebKit

/// What a page asks the user: without these a page's `alert`, `confirm`, `prompt` and file fields do nothing.
extension MacWebViewCoordinator {
    func webView(
        _ webView: WKWebView,
        runJavaScriptAlertPanelWithMessage message: String,
        initiatedByFrame frame: WKFrameInfo
    ) async {
        _ = await show(alert(message, buttons: [L10n.Alerts.Alert.ok]), over: webView)
    }

    func webView(
        _ webView: WKWebView,
        runJavaScriptConfirmPanelWithMessage message: String,
        initiatedByFrame frame: WKFrameInfo
    ) async -> Bool {
        await show(alert(message, buttons: [L10n.Alerts.Confirm.ok, L10n.Alerts.Confirm.cancel]), over: webView) ==
            .alertFirstButtonReturn
    }

    func webView(
        _ webView: WKWebView,
        runJavaScriptTextInputPanelWithPrompt prompt: String,
        defaultText: String?,
        initiatedByFrame frame: WKFrameInfo
    ) async -> String? {
        let alert = alert(prompt, buttons: [L10n.Alerts.Prompt.ok, L10n.Alerts.Prompt.cancel])
        let field = NSTextField(string: defaultText ?? "")
        field.frame = NSRect(x: 0, y: 0, width: 260, height: 24)
        field.setAccessibilityLabel(prompt)
        alert.accessoryView = field
        alert.window.initialFirstResponder = field
        return await show(alert, over: webView) == .alertFirstButtonReturn ? field.stringValue : nil
    }

    func webView(
        _ webView: WKWebView,
        runOpenPanelWith parameters: WKOpenPanelParameters,
        initiatedByFrame frame: WKFrameInfo
    ) async -> [URL]? {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = parameters.allowsMultipleSelection
        panel.canChooseDirectories = parameters.allowsDirectories
        panel.canChooseFiles = !parameters.allowsDirectories
        guard let window = webView.window else { return nil }
        return await panel.beginSheetModal(for: window) == .OK ? panel.urls : nil
    }

    private func alert(_ message: String, buttons: [String]) -> NSAlert {
        let alert = NSAlert()
        alert.messageText = message
        buttons.forEach { alert.addButton(withTitle: $0) }
        return alert
    }

    private func show(_ alert: NSAlert, over webView: WKWebView) async -> NSApplication.ModalResponse {
        // Nobody can answer a page whose window is gone.
        guard let window = webView.window else { return .cancel }
        return await alert.beginSheetModal(for: window)
    }
}
#endif
