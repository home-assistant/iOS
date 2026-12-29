import Foundation
import Shared

final class BarcodeScannerViewModel: ObservableObject {
    enum AbortReason: String {
        case canceled
        case alternativeOptions = "alternative_options"
    }

    private let onScanned: (_ code: String, _ format: String) -> Void
    private let onAborted: (AbortReason) -> Void

    /// A scan the app itself asked for.
    init(
        onScanned: @escaping (_ code: String, _ format: String) -> Void,
        onAborted: @escaping (AbortReason) -> Void = { _ in }
    ) {
        self.onScanned = onScanned
        self.onAborted = onAborted
    }

    /// A scan the frontend asked for, which is told what came of it in reply to its message.
    convenience init(incomingMessageId: Int) {
        self.init(
            onScanned: { Self.sendToFrontend(code: $0, format: $1, incomingMessageId: incomingMessageId) },
            onAborted: { Self.sendToFrontend(reason: $0, incomingMessageId: incomingMessageId) }
        )
    }

    func scannedCode(_ code: String, format: String) {
        onScanned(code, format)
    }

    func aborted(_ reason: AbortReason) {
        onAborted(reason)
    }

    private static func sendToFrontend(code: String, format: String, incomingMessageId: Int) {
        Current.sceneManager.webViewControllerPromise
            .done { controller in
                controller.webViewExternalMessageHandler
                    .sendExternalBus(message: .init(
                        id: incomingMessageId,
                        command: WebViewExternalBusOutgoingMessage.barCodeScanResult.rawValue,
                        payload: [
                            "rawValue": code,
                            "format": format,
                        ]
                    ))
                    .cauterize()
            }
    }

    private static func sendToFrontend(reason: AbortReason, incomingMessageId: Int) {
        Current.sceneManager.webViewControllerPromise
            .done { controller in
                controller.webViewExternalMessageHandler.sendExternalBus(message: .init(
                    id: incomingMessageId,
                    command: WebViewExternalBusOutgoingMessage.barCodeScanAborted.rawValue,
                    payload: [
                        "reason": reason.rawValue,
                    ]
                )).cauterize()
            }
    }
}

extension BarcodeScannerViewModel: BarcodeScannerDataModelDelegate {
    func didDetectBarcode(_ code: String, format: String) {
        scannedCode(code, format: format)
    }
}
