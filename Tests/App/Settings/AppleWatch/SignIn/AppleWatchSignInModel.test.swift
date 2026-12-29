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
        /// Answers that come before the one the model is made with.
        var firstReplies: [Swift.Result<PairingReply, Error>] = []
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
            return try (sent.firstReplies.isEmpty ? reply : sent.firstReplies.removeFirst()).get()
        }, pause: {
            let now = Current.date()
            Current.date = { now.addingTimeInterval(2) }
            try Task.checkCancellation()
        })
    }

    /// Also when the watch is signed in, until it has been signed in again.
    @Test func aServerCanBeSignedInToAgain() async {
        let (home, beach) = (makeServer(), makeServer("beach"))
        store.update(from: [WatchContext.signIn.rawValue: ["home": "own", "beach": "own"]])
        let model = AppleWatchSignInModel(
            offer: offer,
            renewing: home,
            store: store,
            waitForLogin: { _ in "code" },
            send: { _, _ in .signedIn },
            askWatch: { [WatchContext.signIn.rawValue: ["home": "own", "beach": "own"]] }
        )
        await model.checkWatch()
        #expect(model.state(of: home, lastKnown: .own) == .signedOut)
        #expect(model.state(of: beach, lastKnown: .own) == .own)
        await model.signIn(to: home)
        #expect(model.state(of: home, lastKnown: .own) == .own)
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
        #expect(model.failure?.error == error)
        #expect(model.failure?.server == server)
        // One that was refused is of no more use.
        #expect(model.failure?.authorization?.code == (error == .refused ? nil : "code"))
        #expect(!model.isSending)
        #expect(store.state(of: server) == .signedOut)
        #expect(error.errorDescription?.isEmpty == false)
    }

    private static let away = Swift.Result<PairingReply, Error>.failure(AppleWatchSignInError.unreachable)

    /// The wrist went down during the login, and comes up again.
    @Test func aWatchThatDoesNotAnswerIsTriedAgain() async {
        let model = makeModel()
        sent.firstReplies = [Self.away, Self.away]
        let server = makeServer()
        await model.signIn(to: server)
        #expect(model.failure == nil)
        #expect(store.state(of: server) == .own)
        #expect(sent.grants.count == 3)
        #expect(Set(sent.grants.map(\.authorizationCode)) == ["code"])
        #expect(sent.logins.count == 1)
    }

    @Test func theWatchIsGivenAMomentBetweenTries() async {
        var tries: [Date] = []
        let model = AppleWatchSignInModel(offer: offer, store: store, waitForLogin: { _ in "code" }, send: { _, _ in
            tries.append(Date())
            if tries.count == 1 {
                throw AppleWatchSignInError.unreachable
            }
            return .signedIn
        })
        await model.signIn(to: makeServer())
        #expect(model.failure == nil)
        #expect(tries.count == 2)
        #expect(tries[1].timeIntervalSince(tries[0]) >= 1.9)
    }

    @Test func tryingAgainTakesTheSameLogin() async throws {
        let model = makeModel()
        sent.firstReplies = Array(repeating: Self.away, count: 31)
        let server = makeServer()
        await model.signIn(to: server)
        // A minute, with two seconds in between.
        #expect(sent.grants.count == 31)
        let failure = try #require(model.failure)
        #expect(failure.error == .unreachable)

        await model.signIn(to: server, with: failure.authorization)
        #expect(model.failure == nil)
        #expect(store.state(of: server) == .own)
        #expect(sent.logins.count == 1)
    }

    /// Home Assistant forgets a login that is not used.
    @Test func aLoginThatIsTooOldIsAskedForAgain() async {
        let model = makeModel()
        let now = Date()
        Current.date = { now }
        let authorization = AppleWatchAuthorization(code: "old")
        #expect(!authorization.isExpired)
        Current.date = { now.addingTimeInterval(9 * 60) }
        #expect(authorization.isExpired)
        await model.signIn(to: makeServer(), with: authorization)
        #expect(sent.logins.count == 1)
        #expect(sent.grants.map(\.authorizationCode) == ["code"])
    }

    private func wait(until condition: () -> Bool) async throws {
        for _ in 0 ..< 500 where !condition() {
            try await Task.sleep(for: .milliseconds(10))
        }
        try #require(condition())
    }

    /// A second tap that comes before the button is disabled.
    @Test func closingStopsTheFirstOfTwoTaps() async throws {
        var logins = 0
        let model = AppleWatchSignInModel(offer: offer, store: store, waitForLogin: { _ in
            logins += 1
            return "code"
        }, send: { _, _ in
            throw AppleWatchSignInError.unreachable
        }, pause: {
            try await Task.sleep(for: .milliseconds(10))
        })
        let server = makeServer()
        model.start(server)
        model.start(server)
        try await wait(until: { model.isSending })
        model.stop()
        try await wait(until: { model.current == nil })
        #expect(logins == 1)
        #expect(model.failure == nil)

        // The next one is taken again.
        model.start(server)
        try await wait(until: { model.isSending })
        #expect(logins == 2)
        model.stop()
        try await wait(until: { model.current == nil })
    }

    @Test func aSignInThatIsClosedIsNotTriedAgain() async {
        let model = makeModel(reply: Self.away)
        let signIn = Task { await model.signIn(to: makeServer()) }
        signIn.cancel()
        await signIn.value
        #expect(sent.grants.count == 1)
        #expect(model.failure == nil)
        #expect(model.current == nil)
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
