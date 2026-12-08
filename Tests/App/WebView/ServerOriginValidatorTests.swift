@testable import HomeAssistant
@testable import Shared
import Testing

/// Which web origins count as the server's own: its configured addresses, with WebKit's port 0 read as
/// the scheme's default, and nothing for a scheme without a known default port.
struct ServerOriginValidatorTests {
    private let sut = ServerOriginValidator(server: .fake { info in
        info.connection.set(address: URL(string: "https://ha.example.com"), for: .external)
        info.connection.set(address: URL(string: "http://192.168.1.2:8123"), for: .internal)
    })

    @Test func theServersOwnAddressesAreAllowed() {
        #expect(sut.isAllowedOrigin(scheme: "https", host: "HA.example.com", port: 0))
        #expect(sut.isAllowedOrigin(scheme: "http", host: "192.168.1.2", port: 8123))
    }

    @Test func otherAddressesAreNot() {
        #expect(!sut.isAllowedOrigin(scheme: "http", host: "ha.example.com", port: nil))
        #expect(!sut.isAllowedOrigin(scheme: "https", host: "evil.example.com", port: 443))
    }

    @Test func aSchemeWithoutADefaultPortIsNeverAllowed() {
        #expect(!sut.isAllowedOrigin(scheme: "ftp", host: "ha.example.com", port: nil))
    }
}
