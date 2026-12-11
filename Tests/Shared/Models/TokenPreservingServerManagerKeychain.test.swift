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

    override func tearDown() {
        upstream = nil
        keychain = nil
        super.tearDown()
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

    func testKeepingStoredTokenLeavesARefreshTokenAnotherProcessStored() throws {
        try upstream.set(encoder.encode(info(token: "Theirs")), key: "server")

        try keychain.setKeepingStoredToken(encoder.encode(info(token: "Mine", webhookID: "changed")), key: "server")

        let result = try stored("server")
        XCTAssertEqual(result.token.refreshToken, "TheirsRefresh")
        XCTAssertEqual(result.token.accessToken, "TheirsAccess")
        XCTAssertEqual(result.connection.webhookID, "changed")
    }

    func testKeepingStoredTokenKeepsDoingSoOnEverySave() throws {
        try upstream.set(encoder.encode(info(token: "Theirs")), key: "server")

        try keychain.setKeepingStoredToken(encoder.encode(info(token: "Mine", webhookID: "first")), key: "server")
        try keychain.setKeepingStoredToken(encoder.encode(info(token: "Mine", webhookID: "second")), key: "server")

        let result = try stored("server")
        XCTAssertEqual(result.token.refreshToken, "TheirsRefresh")
        XCTAssertEqual(result.connection.webhookID, "second")
    }

    func testKeepingStoredTokenStoresTheSaveAsIsWhenTheRefreshTokenIsTheSame() throws {
        let theirs = with(info(token: "Mine")) { $0.token.accessToken = "TheirsAccess" }
        try upstream.set(encoder.encode(theirs), key: "server")

        try keychain.setKeepingStoredToken(encoder.encode(info(token: "Mine", webhookID: "changed")), key: "server")

        let result = try stored("server")
        XCTAssertEqual(result.token.accessToken, "MineAccess")
        XCTAssertEqual(result.connection.webhookID, "changed")
    }

    func testKeepingStoredTokenIgnoresAStoredPlaceholder() throws {
        let placeholder = with(info(token: "Mine")) { $0.token = ServerInfo.mirrorPlaceholderToken }
        try upstream.set(encoder.encode(placeholder), key: "server")

        try keychain.setKeepingStoredToken(encoder.encode(info(token: "Mine")), key: "server")

        XCTAssertEqual(try stored("server").token.refreshToken, "MineRefresh")
    }

    func testKeepingStoredTokenStoresTheSaveAsIsWhenNothingReadableIsStored() throws {
        let data = try encoder.encode(info(token: "Mine"))

        try keychain.setKeepingStoredToken(data, key: "missing")
        try upstream.set(Data("old".utf8), key: "undecodable")
        try keychain.setKeepingStoredToken(data, key: "undecodable")
        try upstream.set(data, key: "server")
        try keychain.setKeepingStoredToken(Data("new".utf8), key: "server")

        XCTAssertEqual(try upstream.getData("missing"), data)
        XCTAssertEqual(try upstream.getData("undecodable"), data)
        XCTAssertEqual(try upstream.getData("server"), Data("new".utf8))
    }

    func testSetReplacesTheRefreshTokenAnotherProcessStored() throws {
        try upstream.set(encoder.encode(info(token: "Theirs")), key: "server")

        try keychain.set(encoder.encode(info(token: "MineRefreshed")), key: "server")

        XCTAssertEqual(try stored("server").token.refreshToken, "MineRefreshedRefresh")
    }

    func testEverythingElseGoesStraightToTheStore() throws {
        let data = try encoder.encode(info(token: "Mine"))
        try keychain.set(data, key: "first")
        try keychain.set(data, key: "second")

        XCTAssertEqual(try keychain.getData("first"), data)
        XCTAssertEqual(try keychain.getStoredData("first"), data)
        XCTAssertEqual(Set(keychain.allKeys()), ["first", "second"])

        try keychain.remove("first")
        XCTAssertEqual(upstream.allKeys(), ["second"])

        try keychain.removeAll()
        XCTAssertTrue(upstream.allKeys().isEmpty)
    }
}
