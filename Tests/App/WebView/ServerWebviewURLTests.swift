@testable import HomeAssistant
@testable import Shared
import Testing

/// The URL the web view loads for a path the frontend or a link asks for: relative paths keep the
/// authentication query and add their own, an absolute URL is only accepted on the server's own address,
/// and a server without an address has nothing to load.
struct ServerWebviewURLTests {
    /// A closed loopback port; nothing is loaded, the URLs are only built.
    private let server = Server.fake { info in
        info.connection.set(address: URL(string: "http://127.0.0.1:9"), for: .external)
    }

    @Test func aRelativePathKeepsTheAuthQueryAndAddsItsOwn() async throws {
        let url = try await #require(server.webviewURL(from: "/lovelace/0?edit=1#cards"))
        let components = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false))

        #expect(components.host == "127.0.0.1")
        #expect(components.path == "/lovelace/0")
        #expect(components.queryItems?.map(\.name) == ["external_auth", "edit"])
        #expect(components.fragment == "cards")
    }

    @Test func aPathThatIsNotAValidURLIsAppendedAsAPathComponent() async throws {
        // A broken percent escape is not a URL Foundation can parse.
        let url = try await #require(server.webviewURL(from: "/a%zz"))

        #expect(url.host == "127.0.0.1")
        #expect(url.path.hasSuffix("a%zz"))
    }

    @Test func anAbsoluteURLIsOnlyAcceptedOnTheServersAddress() async throws {
        let own = try #require(URL(string: "http://127.0.0.1:9/energy"))

        await #expect(server.webviewURL(from: own.absoluteString) == own)
        await #expect(server.webviewURL(from: "http://127.0.0.2:9/energy") == nil)
    }

    @Test func aServerWithoutAnAddressHasNothingToLoad() async {
        let unreachable = Server.fake { info in
            info.connection.set(address: nil, for: .external)
            info.connection.set(address: nil, for: .internal)
            info.connection.set(address: nil, for: .remoteUI)
        }

        await #expect(unreachable.webviewURL(from: "/lovelace") == nil)
        #expect(unreachable.webviewURLUsingLastKnownNetworkState() == nil)
    }
}
