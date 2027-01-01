import WebKit

/// A web view that records the requests it is asked to load instead of loading them, and reports
/// whatever page a test puts it on. Scripts run for real unless `scriptResponse` says how they end.
final class LoadRecordingWebView: WKWebView {
    private(set) var loadedRequests: [URLRequest] = []
    private(set) var evaluatedScripts: [String] = []
    private(set) var pasteCallCount = 0
    var currentURL: URL?
    var scriptResponse: (result: Any?, error: (any Error)?)?

    override var url: URL? { currentURL }

    override func load(_ request: URLRequest) -> WKNavigation? {
        loadedRequests.append(request)
        return nil
    }

    override func paste(_ sender: Any?) {
        pasteCallCount += 1
    }

    override func evaluateJavaScript(
        _ javaScriptString: String,
        completionHandler: (@MainActor (Any?, (any Error)?) -> Void)? = nil
    ) {
        evaluatedScripts.append(javaScriptString)
        guard let scriptResponse else {
            super.evaluateJavaScript(javaScriptString, completionHandler: completionHandler)
            return
        }
        completionHandler?(scriptResponse.result, scriptResponse.error)
    }
}
