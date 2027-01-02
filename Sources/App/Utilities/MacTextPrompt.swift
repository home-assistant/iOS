#if os(macOS)
import AppKit
import Shared

/// Asks for a line of text over a window, as a page's `prompt()` does.
enum MacTextPrompt {
    private static let fieldSize = NSSize(width: 260, height: 24)

    /// Shows the question as a sheet on `window`, or as an app-modal alert without one. Answers `nil` when
    /// it is cancelled.
    static func show(
        _ prompt: String,
        defaultText: String?,
        on window: NSWindow?,
        completion: @escaping (String?) -> Void
    ) {
        let alert = NSAlert()
        alert.messageText = prompt
        alert.addButton(withTitle: L10n.Alerts.Prompt.ok)
        alert.addButton(withTitle: L10n.Alerts.Prompt.cancel)

        let textField = NSTextField(frame: NSRect(origin: .zero, size: fieldSize))
        textField.stringValue = defaultText ?? ""
        alert.accessoryView = textField
        alert.window.initialFirstResponder = textField

        let handle: (NSApplication.ModalResponse) -> Void = { response in
            completion(response == .alertFirstButtonReturn ? textField.stringValue : nil)
        }

        if let window {
            alert.beginSheetModal(for: window, completionHandler: handle)
        } else {
            handle(alert.runModal())
        }
    }
}
#endif
