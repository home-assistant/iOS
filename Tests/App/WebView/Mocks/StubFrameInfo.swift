import WebKit

/// A frame of the external server origin, main or not, showing `request`.
final class StubFrameInfo: WKFrameInfo {
    private let stubbedIsMainFrame: Bool
    private let stubbedRequest: URLRequest
    private let stubbedOrigin: WKSecurityOrigin

    init(isMainFrame: Bool, request: URLRequest, origin: WKSecurityOrigin) {
        self.stubbedIsMainFrame = isMainFrame
        self.stubbedRequest = request
        self.stubbedOrigin = origin
        super.init()
        // WebKit objects made outside WebKit must never be released.
        _ = Unmanaged.passRetained(self)
    }

    override var isMainFrame: Bool { stubbedIsMainFrame }
    override var request: URLRequest { stubbedRequest }
    override var securityOrigin: WKSecurityOrigin { stubbedOrigin }
}
