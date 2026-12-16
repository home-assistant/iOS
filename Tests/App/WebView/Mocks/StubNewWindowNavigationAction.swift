import Foundation
import WebKit

/// A navigation action asking for a new window (no target frame), like a `target="_blank"` link.
final class StubNewWindowNavigationAction: WKNavigationAction {
    private let stubbedRequest: URLRequest

    init(request: URLRequest) {
        self.stubbedRequest = request
        super.init()
        // See `StubNavigationResponse`: WebKit objects made outside WebKit must never be released.
        _ = Unmanaged.passRetained(self)
    }

    override var request: URLRequest { stubbedRequest }
    override var targetFrame: WKFrameInfo? { nil }
}
