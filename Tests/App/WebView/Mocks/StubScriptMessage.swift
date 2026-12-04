import WebKit

/// A script message with a chosen name and body, as the web view's content controller would deliver it.
final class StubScriptMessage: WKScriptMessage {
    private let stubbedName: String
    private let stubbedBody: Any

    init(name: String, body: Any) {
        self.stubbedName = name
        self.stubbedBody = body
        super.init()
        // WebKit objects made outside WebKit must never be released (see `StubNavigationResponse`).
        _ = Unmanaged.passRetained(self)
    }

    override var name: String { stubbedName }
    override var body: Any { stubbedBody }
}
