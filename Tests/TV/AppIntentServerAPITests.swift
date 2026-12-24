import Foundation
@testable import Shared
import Testing

/// Which addresses the TV signs its requests for: only the server's own are ever sent its token.
struct AppIntentServerAPITests {
    private func isOrigin(_ url: String, _ server: String) throws -> Bool {
        try AppIntentServerAPI.isOrigin(of: #require(URL(string: url)), #require(URL(string: server)))
    }

    @Test func theServersOwnPictures() throws {
        let picture = try isOrigin("http://ha.example:8123/api/image", "http://ha.example:8123")
        #expect(picture)
        let withItsPort = try isOrigin("https://ha.example:443/api/image", "https://HA.example")
        #expect(withItsPort)
    }

    @Test(arguments: [
        "https://ha.example/api/image", "http://ha.example/api/image", "http://ha.example.evil.com:8123/x",
        "http://other.example:8123/x",
    ])
    func notThoseOfOthers(url: String) throws {
        let isTheServers = try isOrigin(url, "http://ha.example:8123")
        #expect(!isTheServers)
    }
}
