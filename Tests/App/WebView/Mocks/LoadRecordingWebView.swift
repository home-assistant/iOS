import WebKit

/// A web view that records the requests it is asked to load instead of loading them, and reports
/// whatever page a test puts it on.
final class LoadRecordingWebView: WKWebView {
    private(set) var loadedRequests: [URLRequest] = []
    var currentURL: URL?

    override var url: URL? { currentURL }

    override func load(_ request: URLRequest) -> WKNavigation? {
        loadedRequests.append(request)
        return nil
    }
}
