import WebKit

/// The origin `https://external.example.com` (`ServerFixture.withRemoteConnection`'s external URL), for
/// script messages a test builds itself.
final class StubSecurityOrigin: WKSecurityOrigin {
    override var `protocol`: String { "https" }
    override var host: String { "external.example.com" }
    override var port: Int { 0 }

    /// WebKit only hands out origins itself, so the instance is made through the runtime. It is kept alive
    /// for the rest of the run: WebKit objects made outside WebKit must never be released.
    static func make() -> StubSecurityOrigin? {
        let origin = (StubSecurityOrigin.self as AnyObject)
            .perform(NSSelectorFromString("new"))?
            .takeRetainedValue() as? StubSecurityOrigin
        if let origin {
            _ = Unmanaged.passRetained(origin)
        }
        return origin
    }
}
