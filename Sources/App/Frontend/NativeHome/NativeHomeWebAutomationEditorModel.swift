import Combine
import Foundation

/// Decides when the web version of the automation editor may be left for the native one: at once
/// when there is nothing to lose, and after asking when the web editor holds unsaved changes.
@MainActor
final class NativeHomeWebAutomationEditorModel: ObservableObject {
    /// The web view the editor is in, once it has been built.
    weak var controller: (any WebViewControllerProtocol)?
    /// Whether the user is being asked if the unsaved changes may go.
    @Published var asksToDiscard = false

    private let onUseNativeEditor: () -> Void

    init(onUseNativeEditor: @escaping () -> Void) {
        self.onUseNativeEditor = onUseNativeEditor
    }

    func useNativeEditor() {
        guard let controller else {
            onUseNativeEditor()
            return
        }
        controller.evaluateJavaScript(WebViewJavascriptCommands.hasUnsavedChanges) { [weak self] result, _ in
            // A page that cannot answer, because it never loaded, has nothing to lose.
            if result as? Bool == true {
                self?.asksToDiscard = true
            } else {
                self?.onUseNativeEditor()
            }
        }
    }

    func discardChanges() {
        onUseNativeEditor()
    }
}
