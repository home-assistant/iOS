import WebKit

/// A script message with a chosen body, sent from a chosen frame.
final class FramedScriptMessage: WKScriptMessage {
    private let stubbedBody: Any
    private let stubbedFrameInfo: WKFrameInfo

    init(body: Any, frameInfo: WKFrameInfo) {
        self.stubbedBody = body
        self.stubbedFrameInfo = frameInfo
        super.init()
        // WebKit objects made outside WebKit must never be released.
        _ = Unmanaged.passRetained(self)
    }

    override var name: String { "externalBus" }
    override var body: Any { stubbedBody }
    override var frameInfo: WKFrameInfo { stubbedFrameInfo }
}
