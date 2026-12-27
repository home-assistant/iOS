import Foundation
import HADevicePairing
@testable import HomeAssistant
import PromiseKit
@testable import Shared
import SharedTesting
import Testing

/// Signing the watch in from the phone: what the watch is handed, and what a cancel, a refusal or a watch
/// that is gone leaves on the screen.
@Suite(.sharedState)
@MainActor
struct AppleWatchSignInModelTests {
    private final class Sent {
        var grants: [WatchPairingGrant] = []
        var logins: [String] = []
    }

    private final class RecordingUpdater: AppDatabaseUpdaterProtocol {
        var servers: [String] = []
        func stop() {}
        func update(server: Server, forceUpdate: Bool, showProgress: Bool) {
            servers.append(server.identifier.rawValue)
        }
    }

    private let offer = WatchPairingReceiver().offer
    private let sent = Sent()
    private let store: AppleWatchSignInStore

    init() throws {
        let defaults = try #require(UserDefaults(suiteName: "AppleWatchSignInModelTests-\(UUID().uuidString)"))
        self.store = AppleWatchSignInStore(defaults: defaults, isWatchAppInstalled: { true })
    }

    private func makeServer(_ id: String = "home", address: String? = "http://192.168.1.2:8123") -> Server {
        Server.fake(identifier: .init(rawValue: id)) {
            $0.remoteName = id
            $0.connection.set(address: nil, for: .external)
            $0.connection.set(address: address.flatMap(URL.init(string:)), for: .internal)
            $0.connection.connectionAccessSecurityLevel = .lessSecure
        }
    }

    private func makeModel(
        code: Swift.Result<String, Error> = .success("code"),
        reply: Swift.Result<PairingReply, Error> = .success(.signedIn)
    ) -> AppleWatchSignInModel {
        AppleWatchSignInModel(offer: offer, store: store, waitForLogin: { [sent] page in
            sent.logins.append(page.authDetails.request.serverURL.absoluteString)
            return try code.get()
        }, send: { [sent] _, grant in
            sent.grants.append(grant)
            return try reply.get()
        })
    }

    @Test func oneCodeDoesForEveryServer() async {
        let model = makeModel()
        let servers = [makeServer(), makeServer("beach", address: "http://10.0.0.2:8123")]
        for server in servers {
            #expect(store.state(of: server) == .signedOut)
            await model.signIn(to: server)
            #expect(store.state(of: server) == .own)
        }
        #expect(model.failure == nil)
        #expect(model.current == nil)
        #expect(model.login == nil)
        #expect(sent.logins == ["http://192.168.1.2:8123", "http://10.0.0.2:8123"])
        #expect(sent.grants == ["home", "beach"].map {
            WatchPairingGrant(serverID: $0, serverName: $0, authorizationCode: "code")
        })
    }

    /// The watch shows what the phone has read of the server.
    @Test func aServerIsReadOnceTheWatchCanUseIt() async {
        let updater = RecordingUpdater()
        Current.appDatabaseUpdater = updater
        await makeModel(reply: .success(.refused)).signIn(to: makeServer())
        #expect(updater.servers.isEmpty)
        await makeModel().signIn(to: makeServer())
        #expect(updater.servers == ["home"])
    }

    @Test func closingTheLoginIsNoFailure() async {
        let model = makeModel(code: .failure(PMKError.cancelled))
        await model.signIn(to: makeServer())
        #expect(model.failure == nil)
        #expect(sent.grants.isEmpty)
        #expect(model.current == nil)
    }

    @Test func aLoginThatFailsIsSaid() async {
        let model = makeModel(code: .failure(URLError(.badServerResponse)))
        await model.signIn(to: makeServer())
        #expect(model.failure?.error == .refused)
        #expect(sent.grants.isEmpty)
    }

    @Test(arguments: [
        (Swift.Result<PairingReply, Error>.success(.refused), AppleWatchSignInError.refused),
        (.success(.serverUnreachable), .serverUnreachable(serverName: "home")),
        (.success(.unknown), .updateRequired),
        (.failure(PairingError.invalidMessage), .otherWatch),
        (.failure(AppleWatchSignInError.unreachable), .unreachable),
    ])
    func saysWhatWentWrong(reply: Swift.Result<PairingReply, Error>, error: AppleWatchSignInError) async {
        let model = makeModel(reply: reply)
        let server = makeServer()
        await model.signIn(to: server)
        #expect(model.failure == .init(error: error, server: server))
        #expect(store.state(of: server) == .signedOut)
        #expect(error.errorDescription?.isEmpty == false)
    }

    @Test func aServerWithoutAnAddressIsNotReached() async {
        let model = makeModel()
        await model.signIn(to: makeServer(address: nil))
        #expect(model.failure?.error == .serverUnreachable(serverName: "home"))
        #expect(sent.logins.isEmpty)
    }

    @Test func aCodeOfSomethingElseIsRefused() {
        #expect(throws: AppleWatchSignInError.invalidCode) { try WatchPairingOffer(link: "https://example.com") }
        #expect(throws: AppleWatchSignInError.invalidCode) { try WatchPairingOffer(link: "") }
        #expect(throws: AppleWatchSignInError.updateRequired) {
            try WatchPairingOffer(link: "https://www.home-assistant.io/get-mobile-app#pair-watch?v=2")
        }
    }
}
