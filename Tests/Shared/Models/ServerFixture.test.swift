import Foundation
@testable import Shared
import Testing

struct ServerFixtureTests {
    @Test func lessSecureAccessReachesOnlyItsInternalURL() {
        let server = ServerFixture.withLessSecureAccess

        #expect(server.identifier.rawValue == "less-secure")
        #expect(server.info.name == "Less Secure Server")
        #expect(server.info.connection.connectionAccessSecurityLevel == .lessSecure)
        #expect(server.info.connection.address(for: .internal) == URL(string: "http://internal.example.com"))
        #expect(server.info.connection.address(for: .external) == nil)
    }
}
