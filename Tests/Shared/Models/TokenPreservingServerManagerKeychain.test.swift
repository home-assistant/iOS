@testable import Shared
import XCTest

class TokenPreservingServerManagerKeychainTests: XCTestCase {
    private var upstream: FakeServerManagerKeychain!
    private var keychain: TokenPreservingServerManagerKeychain!
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    override func setUp() {
        super.setUp()
        upstream = FakeServerManagerKeychain()
        keychain = TokenPreservingServerManagerKeychain(upstream: upstream)
    }

    private func info(token name: String, webhookID: String = "webhook") -> ServerInfo {
        with(ServerInfo.fake()) {
            $0.connection.webhookID = webhookID
            $0.token = .init(
                accessToken: "\(name)Access",
                refreshToken: "\(name)Refresh",
                expiration: Date(timeIntervalSinceReferenceDate: 100)
            )
        }
    }

    private func stored(_ key: String) throws -> ServerInfo {
        try decoder.decode(ServerInfo.self, from: XCTUnwrap(upstream.getData(key)))
    }

    func testFirstWriteIsStoredAsIs() throws {
        let data = try encoder.encode(info(token: "Mine"))

        try keychain.set(data, key: "server")

        XCTAssertEqual(try upstream.getData("server"), data)
        XCTAssertEqual(keychain.allKeys(), ["server"])
    }

    func testWriteThatDoesNotChangeTheTokenKeepsTheOneAnotherProcessStored() throws {
        try upstream.set(encoder.encode(info(token: "Mine")), key: "server")
        _ = try keychain.getData("server")
        try upstream.set(encoder.encode(info(token: "Theirs")), key: "server")

        try keychain.set(encoder.encode(info(token: "Mine", webhookID: "changed")), key: "server")

        let result = try stored("server")
        XCTAssertEqual(result.token.refreshToken, "TheirsRefresh")
        XCTAssertEqual(result.connection.webhookID, "changed")
    }

    func testAccessTokenAnotherProcessStoredIsNotKeptWhenTheRefreshTokenIsTheSame() throws {
        let theirs = with(info(token: "Mine")) { $0.token.accessToken = "TheirsAccess" }
        try upstream.set(encoder.encode(info(token: "Mine")), key: "server")
        _ = try keychain.getData("server")
        try upstream.set(encoder.encode(theirs), key: "server")

        try keychain.set(encoder.encode(info(token: "Mine", webhookID: "changed")), key: "server")

        XCTAssertEqual(try stored("server").token.accessToken, "MineAccess")
    }

    func testPlaceholderAnotherProcessStoredIsNotKept() throws {
        let placeholder = with(info(token: "Mine")) { $0.token = ServerInfo.mirrorPlaceholderToken }
        try upstream.set(encoder.encode(info(token: "Mine")), key: "server")
        _ = try keychain.getData("server")
        try upstream.set(encoder.encode(placeholder), key: "server")

        try keychain.set(encoder.encode(info(token: "Mine", webhookID: "changed")), key: "server")

        XCTAssertEqual(try stored("server").token.refreshToken, "MineRefresh")
    }

    func testWriteOfANewTokenReplacesTheOneAnotherProcessStored() throws {
        try upstream.set(encoder.encode(info(token: "Mine")), key: "server")
        _ = try keychain.getData("server")
        try upstream.set(encoder.encode(info(token: "Theirs")), key: "server")

        try keychain.set(encoder.encode(info(token: "MineRefreshed")), key: "server")

        XCTAssertEqual(try stored("server").token.refreshToken, "MineRefreshedRefresh")
    }

    func testWriteIsStoredAsIsWhenNoOtherProcessChangedTheToken() throws {
        try keychain.set(encoder.encode(info(token: "Mine")), key: "server")

        try keychain.set(encoder.encode(info(token: "Mine", webhookID: "changed")), key: "server")

        let result = try stored("server")
        XCTAssertEqual(result.token.refreshToken, "MineRefresh")
        XCTAssertEqual(result.connection.webhookID, "changed")
    }

    func testOwnWritesAreNotMistakenForAnotherProcess() throws {
        try keychain.set(encoder.encode(info(token: "Mine")), key: "server")
        try keychain.set(encoder.encode(info(token: "MineRefreshed")), key: "server")

        try keychain.set(encoder.encode(info(token: "MineRefreshed", webhookID: "changed")), key: "server")

        XCTAssertEqual(try stored("server").token.refreshToken, "MineRefreshedRefresh")
    }

    func testUndecodableDataIsStoredAsIs() throws {
        try upstream.set(Data("old".utf8), key: "server")
        _ = try keychain.getData("server")

        try keychain.set(Data("new".utf8), key: "server")

        XCTAssertEqual(try upstream.getData("server"), Data("new".utf8))
    }

    func testRemovedServerIsForgotten() throws {
        try keychain.set(encoder.encode(info(token: "Mine")), key: "server")
        try keychain.remove("server")
        XCTAssertNil(try upstream.getData("server"))
        try upstream.set(encoder.encode(info(token: "Theirs")), key: "server")

        try keychain.set(encoder.encode(info(token: "Mine")), key: "server")

        XCTAssertEqual(try stored("server").token.refreshToken, "MineRefresh")
    }

    func testRemoveAllForgetsEveryServer() throws {
        try keychain.set(encoder.encode(info(token: "Mine")), key: "server")
        try keychain.removeAll()
        XCTAssertTrue(upstream.allKeys().isEmpty)
        try upstream.set(encoder.encode(info(token: "Theirs")), key: "server")

        try keychain.set(encoder.encode(info(token: "Mine")), key: "server")

        XCTAssertEqual(try stored("server").token.refreshToken, "MineRefresh")
    }
}
