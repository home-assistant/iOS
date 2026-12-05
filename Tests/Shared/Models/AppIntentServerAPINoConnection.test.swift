import Foundation
@testable import Shared
import SharedTesting
import Testing

/// An App Intent run against a server with no usable URL fails up front with "no server" instead of
/// waiting on a connection that can never open.
@Suite(.isolatedEnvironment)
struct AppIntentServerAPINoConnectionTests {
    private let server = Server.fake { info in
        info.connection.set(address: nil, for: .external)
    }

    @Test func entitiesOfOneDomainNeedAConnection() async {
        await #expect(throws: ShortcutAppIntentError.self) {
            try await AppIntentServerAPI.entities(server: server, domain: .light)
        }
    }

    @Test func entitiesOfSeveralDomainsNeedAConnection() async {
        await #expect(throws: ShortcutAppIntentError.self) {
            try await AppIntentServerAPI.entities(server: server, domains: [.light, .switch])
        }
    }
}
