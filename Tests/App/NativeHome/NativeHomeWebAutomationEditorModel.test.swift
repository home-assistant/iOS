import Foundation
@testable import HomeAssistant
import Testing

/// The web editor is left at once when there is nothing to lose, and only after asking when there is.
@MainActor
struct NativeHomeWebAutomationEditorModelTests {
    @Test func unsavedChangesAreAskedAboutFirst() {
        var switches = 0
        let controller = MockWebViewController()
        let model = NativeHomeWebAutomationEditorModel { switches += 1 }
        model.controller = controller

        model.useNativeEditor()
        #expect(controller.lastEvaluatedJavaScriptScript == WebViewJavascriptCommands.hasUnsavedChanges)
        controller.lastEvaluatedJavaScriptCompletion?(true, nil)

        #expect(model.asksToDiscard)
        #expect(switches == 0)

        model.discardChanges()
        #expect(switches == 1)
    }

    @Test func withNothingToLoseTheNativeEditorTakesOver() {
        var switches = 0
        let controller = MockWebViewController()
        let model = NativeHomeWebAutomationEditorModel { switches += 1 }
        model.controller = controller

        model.useNativeEditor()
        controller.lastEvaluatedJavaScriptCompletion?(false, nil)
        #expect(switches == 1)

        // A page that never loaded fails to answer.
        model.useNativeEditor()
        controller.lastEvaluatedJavaScriptCompletion?(nil, URLError(.notConnectedToInternet))
        #expect(switches == 2)
        #expect(!model.asksToDiscard)
    }

    @Test func withNoWebViewTheNativeEditorTakesOver() {
        var switches = 0
        let model = NativeHomeWebAutomationEditorModel { switches += 1 }

        model.useNativeEditor()

        #expect(switches == 1)
    }
}
