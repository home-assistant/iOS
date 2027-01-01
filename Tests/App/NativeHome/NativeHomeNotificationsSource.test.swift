import Foundation
import HADashboardUIKit
@testable import HomeAssistant
import OHHTTPStubs
import OHHTTPStubsSwift
@testable import Shared
import SharedTesting
import Testing

/// What a screen of notifications gets from where they come: the pictures of their messages are the
/// server's to give.
///
/// `.sharedState`: HTTP stubs are process-wide, and the server and its API are installed per test.
@Suite(.sharedState)
@MainActor
struct NativeHomeNotificationsSourceTests {
    private static let host = "a3-notification-pictures.example.com"

    /// Notifications with only a server behind them.
    private final class Source: ObservableObject, NativeHomeNotificationsSource {
        let notifications: [NativeHomeNotification] = []
        let serverClient: DashboardServerClient

        init(serverClient: DashboardServerClient) {
            self.serverClient = serverClient
        }
    }

    @Test func aMessagesPictureIsFetchedFromTheServerByItsWholePath() async {
        var info = ServerInfo.fake()
        info.connection.set(address: URL(string: "http://\(Self.host):8123"), for: .external)
        let server = DashboardTestServer.install(serverInfo: info)
        var query: String?
        let descriptor = stub(condition: isHost(Self.host) && isPath("/api/homekit/pairingqr")) { request in
            query = request.url?.query
            return HTTPStubsResponse(
                data: Data(#"<svg width="30" height="20"><rect width="30" height="20"/></svg>"#.utf8),
                statusCode: 200,
                headers: ["Content-Type": "image/svg+xml"]
            )
        }
        defer { HTTPStubs.removeStub(descriptor) }

        let picture = await Source(serverClient: server.client).notificationPictures
            .picture(at: "/api/homekit/pairingqr?entry-secret")

        #expect(picture?.size == CGSize(width: 30, height: 20))
        #expect(query == "entry-secret")
    }
}
