import CryptoKit
import Foundation
import HAAuthKitUI
import HADevicePairing
@testable import HomeAssistant
import PromiseKit
@testable import Shared
import SharedTesting
import Testing

/// Signing an Apple TV in: which server address the login runs at, what the TV is handed, and what a
/// cancel, a refusal or a TV that is gone leaves on the screen.
@Suite(.sharedState)
@MainActor
struct AppleTVSignInModelTests {
    private let offer = PairingOffer(
        deviceName: "Living Room",
        hosts: ["192.168.1.20"],
        port: 5000,
        publicKey: Data(repeating: 1, count: 32),
        sessionID: Data(repeating: 2, count: 16)
    )

    private final class Sent {
        var grants: [PairingGrant] = []
    }

    private func makeServer(
        internalURL: String? = "http://192.168.1.2:8123",
        externalURL: String? = "https://external.example.com",
        remoteUIURL: String? = nil,
        clientCertificate: ClientCertificate? = nil
    ) -> Server {
        Server.fake(identifier: "tv-server", initial: ServerInfo(
            name: "Test Server",
            connection: .init(
                externalURL: externalURL.flatMap(URL.init(string:)),
                internalURL: internalURL.flatMap(URL.init(string:)),
                cloudhookURL: nil,
                remoteUIURL: remoteUIURL.flatMap(URL.init(string:)),
                webhookID: "webhook-id",
                webhookSecret: nil,
                internalSSIDs: nil,
                internalHardwareAddresses: nil,
                isLocalPushEnabled: false,
                securityExceptions: .init(),
                connectionAccessSecurityLevel: .lessSecure,
                clientCertificate: clientCertificate
            ),
            token: .init(accessToken: "phone-access", refreshToken: "phone-refresh", expiration: .distantFuture),
            version: "2026.12"
        ))
    }

    private func makeModel(
        code: Swift.Result<String, Error> = .success("code-1"),
        reply: Swift.Result<PairingReply, Error> = .success(.signedIn),
        sent: Sent = Sent()
    ) -> AppleTVSignInModel {
        AppleTVSignInModel(
            offer: offer,
            waitForLogin: { _ in try code.get() },
            send: { _, grant in
                sent.grants.append(grant)
                return try reply.get()
            }
        )
    }

    @Test func handsTheTVACodeAndNothingOfThePhones() async throws {
        let sent = Sent()
        let model = makeModel(sent: sent)
        await model.signIn(to: makeServer())

        #expect(model.state == .signedIn)
        #expect(model.login == nil)
        #expect(model.error == nil)
        let grant = try #require(sent.grants.first)
        #expect(sent.grants.count == 1)
        #expect(grant.authorizationCode == "code-1")
        #expect(grant.serverName == "Test Server")
        #expect(grant.serverURLs.map(\.absoluteString) == ["http://192.168.1.2:8123", "https://external.example.com"])
        let text = try String(decoding: JSONEncoder().encode(grant), as: UTF8.self)
        #expect(!text.contains("phone-access"))
        #expect(!text.contains("phone-refresh"))
    }

    @Test func theCodeIsForTheClientTheLoginRanAs() async throws {
        let sent = Sent()
        var page: OnboardingAuthLoginViewModel?
        let model = AppleTVSignInModel(
            offer: offer,
            waitForLogin: {
                page = $0
                return "code-1"
            },
            send: { _, grant in
                sent.grants.append(grant)
                return .signedIn
            }
        )
        await model.signIn(to: makeServer())
        let login = try #require(page)
        #expect(sent.grants.first?.clientID == login.authDetails.request.client.clientID)
    }

    @Test func theHomeAddressComesFirstAndNoneTwice() {
        let server = makeServer(
            internalURL: "http://192.168.1.2:8123",
            externalURL: "http://192.168.1.2:8123",
            remoteUIURL: "https://remote.example.com"
        )
        #expect(AppleTVSignInModel.addresses(of: server.info.connection).map(\.absoluteString) == [
            "http://192.168.1.2:8123", "https://remote.example.com",
        ])
    }

    @Test func cancellingTheLoginSaysNothing() async {
        let sent = Sent()
        let model = makeModel(code: .failure(PMKError.cancelled), sent: sent)
        await model.signIn(to: makeServer())
        #expect(model.state == .ready)
        #expect(model.error == nil)
        #expect(sent.grants.isEmpty)
    }

    @Test(arguments: [
        (PairingReply.refused, AppleTVSignInError.refused),
        (.serverUnreachable, .serverUnreachable(serverName: "Test Server")),
        (.unknown, .updateRequired),
    ])
    func saysWhatTheTVAnswered(reply: PairingReply, error: AppleTVSignInError) async {
        let model = makeModel(reply: .success(reply))
        await model.signIn(to: makeServer())
        #expect(model.state == .ready)
        #expect(model.error == error)
    }

    @Test func saysWhenTheTVIsGoneAndCanBeTriedAgain() async {
        let sent = Sent()
        var replies: [Swift.Result<PairingReply, Error>] = [.failure(PairingError.unreachable), .success(.signedIn)]
        let model = AppleTVSignInModel(offer: offer, waitForLogin: { _ in "code" }, send: { _, grant in
            sent.grants.append(grant)
            return try replies.removeFirst().get()
        })
        await model.signIn(to: makeServer())
        #expect(model.error == .unreachable)
        await model.signIn(to: makeServer())
        #expect(model.state == .signedIn)
        #expect(model.error == nil)
    }

    @Test func aServerWithoutAnAddressIsRefusedBeforeTheLogin() async {
        let sent = Sent()
        let model = makeModel(sent: sent)
        await model.signIn(to: makeServer(internalURL: nil, externalURL: nil))
        #expect(model.error == .serverUnreachable(serverName: "Test Server"))
        #expect(sent.grants.isEmpty)
    }

    @Test func anythingElseThatGoesWrongIsARefusal() async {
        let model = makeModel(code: .failure(URLError(.badServerResponse)))
        await model.signIn(to: makeServer())
        #expect(model.state == .ready)
        #expect(model.error == .refused)
    }

    @Test func aSecondTapWhileSigningInDoesNothing() async {
        var model: AppleTVSignInModel?
        let server = makeServer()
        var logins = 0
        model = AppleTVSignInModel(offer: offer, waitForLogin: { _ in
            logins += 1
            await model?.signIn(to: server)
            return "code"
        }, send: { _, _ in .signedIn })
        await model?.signIn(to: server)
        #expect(logins == 1)
        #expect(model?.state == .signedIn)
    }

    /// The login and the sending the app really does: the code is read off where the server's page ends,
    /// and a TV with no address left is said to be gone.
    @Test func readsTheCodeOffTheLoginAndLooksForTheTV() async throws {
        let gone = PairingOffer(
            deviceName: "Living Room",
            hosts: [],
            port: 5000,
            publicKey: Curve25519.KeyAgreement.PrivateKey().publicKey.rawRepresentation,
            sessionID: Data(repeating: 2, count: 16)
        )
        let model = AppleTVSignInModel(offer: gone)
        let signIn = Task { await model.signIn(to: makeServer()) }
        while model.login == nil {
            await Task.yield()
        }
        let callback = try #require(URL(string: "homeassistant://auth-callback?code=code-1"))
        model.login?.onCompletion?(.success(HALoginResult(callbackURL: callback, resolvedServerURL: nil)))
        await signIn.value
        #expect(model.state == .ready)
        #expect(model.error == .unreachable)
    }

    @Test func aServerWithAClientCertificateIsRefusedBeforeTheLogin() async {
        let sent = Sent()
        let model = makeModel(sent: sent)
        await model.signIn(to: makeServer(
            clientCertificate: ClientCertificate(keychainIdentifier: "id", displayName: "Mine")
        ))
        #expect(model.error == .clientCertificateRequired(serverName: "Test Server"))
        #expect(sent.grants.isEmpty)
    }
}
