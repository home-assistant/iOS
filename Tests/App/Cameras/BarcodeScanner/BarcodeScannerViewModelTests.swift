@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// What the scanner tells the frontend over the external bus: a scanned code, or why scanning
/// stopped, each in reply to the frontend's request.
///
/// `.sharedState`: the messages go through the scene's web view controller, which is process-wide.
@Suite(.sharedState)
@MainActor
struct BarcodeScannerViewModelTests {
    private func withController(_ body: (MockWebViewExternalMessageHandler) async throws -> Void) async throws {
        let controller = IdleWebViewController.make()
        let handler = MockWebViewExternalMessageHandler()
        controller.webViewExternalMessageHandler = handler
        Current.sceneManager.setWebViewController(controller)
        try await body(handler)
    }

    private func waitForMessage(_ handler: MockWebViewExternalMessageHandler) async -> WebSocketMessage? {
        let deadline = Date().addingTimeInterval(30)
        while handler.sendExternalBusMessage == nil, Date() < deadline {
            try? await Task.sleep(nanoseconds: 10_000_000)
        }
        return handler.sendExternalBusMessage
    }

    @Test func aScannedCodeIsSentToTheFrontend() async throws {
        try await withController { handler in
            let viewModel = BarcodeScannerViewModel(incomingMessageId: 42)
            viewModel.didDetectBarcode("https://example.com", format: "qr_code")

            let message = try await #require(waitForMessage(handler))
            #expect(message.ID == 42)
            #expect(message.command == WebViewExternalBusOutgoingMessage.barCodeScanResult.rawValue)
            #expect(message.Payload?["rawValue"] as? String == "https://example.com")
            #expect(message.Payload?["format"] as? String == "qr_code")
        }
    }

    @Test(arguments: [
        (BarcodeScannerViewModel.AbortReason.canceled, "canceled"),
        (.alternativeOptions, "alternative_options"),
    ])
    func stoppingTellsTheFrontendWhy(reason: BarcodeScannerViewModel.AbortReason, sent: String) async throws {
        try await withController { handler in
            let viewModel = BarcodeScannerViewModel(incomingMessageId: 7)
            viewModel.aborted(reason)

            let message = try await #require(waitForMessage(handler))
            #expect(message.ID == 7)
            #expect(message.command == WebViewExternalBusOutgoingMessage.barCodeScanAborted.rawValue)
            #expect(message.Payload?["reason"] as? String == sent)
        }
    }
}
