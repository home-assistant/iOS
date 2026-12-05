import Foundation
import WebKit

/// A navigation that asks for a new window (`target="_blank"`), as WebKit hands it to the UI
/// delegate: no target frame, and the request for `url`.
final class NewWindowNavigationAction: WKNavigationAction {
    private let url: URL?

    init(url: URL?) {
        self.url = url
        super.init()
    }

    override var request: URLRequest {
        var request = URLRequest(url: URL(string: "about:blank")!)
        request.url = url
        return request
    }

    override var targetFrame: WKFrameInfo? {
        nil
    }
}
