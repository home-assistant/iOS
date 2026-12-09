import WebKit

/// Records the script messages passed on to it.
final class RecordingScriptMessageHandler: NSObject, WKScriptMessageHandler {
    private(set) var receivedMessages: [WKScriptMessage] = []

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        receivedMessages.append(message)
    }
}
