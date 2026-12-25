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
        var logins: [String] = []
    }

    private func makeServer(
        internalURL: String? = "http://192.168.1.2:8123",
        externalURL: String? = "https://external.example.com",
        remoteUIURL: String? = nil,
        security: ConnectionSecurityLevel = .lessSecure,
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
                connectionAccessSecurityLevel: security,
                clientCertificate: clientCertificate
            ),
            token: .init(accessToken: "phone-access", refreshToken: "phone-refresh", expiration: .distantFuture),
            version: "2026.12"
        ))
    }

    private func makeModel(
        answers: [String: AppleTVAddressCheck.Answer] = [:],
        code: Swift.Result<String, Error> = .success("code-1"),
        reply: Swift.Result<PairingReply, Error> = .success(.signedIn),
        sent: Sent = Sent()
    ) -> AppleTVSignInModel {
        AppleTVSignInModel(
            offer: offer,
            check: { url, _ in answers[url.absoluteString] ?? .notFound },
            waitForLogin: { page in
                sent.logins.append(page.authDetails.request.serverURL.absoluteString)
                return try code.get()
            },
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
        (.certificateUnusable, .clientCertificateUnusable),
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

    // MARK: - A server with a client certificate

    private static let home = "http://192.168.1.2:8123"
    private static let away = "https://external.example.com"
    private let certificate = ClientCertificate(keychainIdentifier: "id", displayName: "Mine")

    /// The certificate is for the address away from home: the Apple TV is at home.
    @Test func onlyTheAddressesThatDoWithoutTheCertificateAreHandedOver() async throws {
        let sent = Sent()
        let model = makeModel(answers: [Self.home: .found, Self.away: .clientCertificateRequired], sent: sent)
        await model.signIn(to: makeServer(clientCertificate: certificate))
        #expect(model.state == .signedIn)
        #expect(sent.logins == [Self.home])
        let grant = try #require(sent.grants.first)
        #expect(grant.serverURLs.map(\.absoluteString) == [Self.home])
    }

    @Test func aServerWhoseEveryAddressNeedsTheCertificateIsRefusedBeforeTheLogin() async {
        let sent = Sent()
        let model = makeModel(
            answers: [Self.home: .clientCertificateRequired, Self.away: .clientCertificateRequired],
            sent: sent
        )
        await model.signIn(to: makeServer(clientCertificate: certificate))
        #expect(model.state == .ready)
        #expect(model.error == .updateRequired)
        #expect(sent.logins.isEmpty)
        #expect(sent.grants.isEmpty)
    }

    @Test func aServerThatDoesNotAnswerIsNotSaidToNeedTheCertificate() async {
        let model = makeModel()
        await model.signIn(to: makeServer(clientCertificate: certificate))
        #expect(model.error == .serverUnreachable(serverName: "Test Server"))
    }

    /// The person asked for their password not to go over a network in the clear.
    @Test func theLoginIsNotMovedToAnAddressInTheClear() async {
        let sent = Sent()
        let model = makeModel(answers: [Self.home: .found, Self.away: .clientCertificateRequired], sent: sent)
        await model.signIn(to: makeServer(security: .mostSecure, clientCertificate: certificate))
        #expect(model.error == .updateRequired)
        #expect(sent.logins.isEmpty)
    }

    /// They opted out of Home Assistant Link, whose address the app still has.
    @Test func theLoginIsNotMovedToTheCloudOfOneWhoOptedOut() async {
        let sent = Sent()
        let cloud = "https://remote.ui.nabu.casa"
        let server = makeServer(internalURL: nil, remoteUIURL: cloud, clientCertificate: certificate)
        server.update { $0.connection.useCloud = false }
        let model = makeModel(answers: [cloud: .found, Self.away: .clientCertificateRequired], sent: sent)
        await model.signIn(to: server)
        #expect(model.error == .updateRequired)
        #expect(sent.logins.isEmpty)
    }

    /// Some servers ask for a certificate and do without one.
    @Test func theLoginGoesOnWithoutACertificate() async throws {
        var page: OnboardingAuthLoginViewModel?
        let model = AppleTVSignInModel(offer: offer, waitForLogin: {
            page = $0
            return "code"
        }, send: { _, _ in .signedIn })
        await model.signIn(to: makeServer())
        let details = try #require(page).authDetails
        #expect(details.continuesWithoutClientCertificate)
        let plain = try OnboardingAuthDetails(baseURL: details.request.serverURL)
        #expect(details != plain)
    }

    @Test func noLoginComesUpOnceTheSheetIsGone() async throws {
        let sent = Sent()
        var model: AppleTVSignInModel?
        model = AppleTVSignInModel(offer: offer, check: { _, _ in
            await MainActor.run { model?.isShown = false }
            return .found
        }, waitForLogin: { page in
            sent.logins.append(page.authDetails.request.serverURL.absoluteString)
            return "code"
        }, send: { _, _ in .signedIn })
        let address = try #require(URL(string: Self.home))
        await model?.signIn(toAddress: address)
        #expect(model?.state == .ready)
        #expect(model?.error == nil)
        #expect(sent.logins.isEmpty)
    }

    // MARK: - Copying the certificate

    private let material = ClientCertificateTransferItem(
        keychainIdentifier: "id",
        displayName: "Mine",
        p12Data: Data([1, 2, 3]),
        password: "secret"
    )

    private func offer(takesCertificate: Bool) -> PairingOffer {
        PairingOffer(
            deviceName: offer.deviceName,
            hosts: offer.hosts,
            port: offer.port,
            publicKey: offer.publicKey,
            sessionID: offer.sessionID,
            takesCertificate: takesCertificate
        )
    }

    private func makeCertificateModel(
        takesCertificate: Bool = true,
        hasMaterial: Bool = true,
        home: AppleTVAddressCheck.Answer = .found,
        away: AppleTVAddressCheck.Answer = .clientCertificateRequired,
        sent: Sent,
        logins: @escaping (OnboardingAuthLoginViewModel) -> Void = { _ in }
    ) -> AppleTVSignInModel {
        AppleTVSignInModel(
            offer: offer(takesCertificate: takesCertificate),
            material: { [material] _ in hasMaterial ? material : nil },
            check: { url, _ in url.absoluteString == Self.home ? home : away },
            waitForLogin: { page in
                logins(page)
                sent.logins.append(page.authDetails.request.serverURL.absoluteString)
                return "code"
            },
            send: { _, grant in
                sent.grants.append(grant)
                return .signedIn
            }
        )
    }

    private func signIn(
        _ model: AppleTVSignInModel,
        copies: Bool
    ) async -> AppleTVSignInModel.CertificateQuestion? {
        let server = makeServer(clientCertificate: certificate)
        var isOver = false
        let signIn = Task {
            await model.signIn(to: server)
            isOver = true
        }
        await LoadTolerantDeadline.waitUntil { model.certificateQuestion != nil || isOver }
        let question = model.certificateQuestion
        model.answerCertificateQuestion(copies: copies)
        let hasEnded = await LoadTolerantDeadline.waitUntil { isOver }
        #expect(hasEnded)
        signIn.cancel()
        return question
    }

    @Test func aCertificateIsCopiedOnceThePersonSaysSo() async throws {
        let sent = Sent()
        var page: OnboardingAuthLoginViewModel?
        let model = makeCertificateModel(sent: sent) { page = $0 }
        let question = await signIn(model, copies: true)
        #expect(question?.serverName == "Test Server")
        #expect(model.state == .signedIn)
        #expect(page?.authDetails.clientCertificate == certificate)
        #expect(page?.authDetails.clientCertificateURLs?.map(\.absoluteString) == [Self.home, Self.away])
        let grant = try #require(sent.grants.first)
        #expect(grant.certificate == PairingCertificate(pkcs12: Data([1, 2, 3]), password: "secret"))
        #expect(grant.serverURLs.map(\.absoluteString) == [Self.home, Self.away])
    }

    /// What the check reads may be there for anyone while the rest is not.
    @Test func aCertificateIsAskedAboutWhateverTheAddressesAnswer() async throws {
        let sent = Sent()
        let model = makeCertificateModel(away: .found, sent: sent)
        let question = await signIn(model, copies: true)
        #expect(question != nil)
        #expect(sent.grants.first?.certificate != nil)
    }

    /// The usual address is of no use from here.
    @Test(arguments: [(home, away), (away, home)])
    func theLoginIsAtAnAddressThatAnswers(gone: String, there: String) async throws {
        let sent = Sent()
        let model = makeCertificateModel(
            home: gone == Self.home ? .notFound : .clientCertificateRequired,
            away: gone == Self.away ? .notFound : .clientCertificateRequired,
            sent: sent
        )
        _ = await signIn(model, copies: true)
        #expect(sent.logins == [there])
        let grant = try #require(sent.grants.first)
        #expect(grant.serverURLs.count == 2)
    }

    /// Only the address in the clear answers, where the password is not to go.
    @Test func thereMayBeNowhereToLogIn() async {
        let sent = Sent()
        let model = makeCertificateModel(home: .found, away: .notFound, sent: sent)
        let server = makeServer(security: .mostSecure, clientCertificate: certificate)
        var isOver = false
        let signIn = Task {
            await model.signIn(to: server)
            isOver = true
        }
        defer { signIn.cancel() }
        await LoadTolerantDeadline.waitUntil { model.certificateQuestion != nil || isOver }
        model.answerCertificateQuestion(copies: true)
        await LoadTolerantDeadline.waitUntil { isOver }
        #expect(model.error == .serverUnreachable(serverName: "Test Server"))
        #expect(sent.logins.isEmpty)
    }

    @Test func withoutItTheAppleTVGetsTheOtherAddresses() async throws {
        let sent = Sent()
        let model = makeCertificateModel(sent: sent)
        let question = await signIn(model, copies: false)
        #expect(question != nil)
        let grant = try #require(sent.grants.first)
        #expect(grant.certificate == nil)
        #expect(grant.serverURLs.map(\.absoluteString) == [Self.home])
        #expect(sent.logins == [Self.home])
    }

    @Test func aServerThatNeedsItEverywhereIsNotSignedInToWithout() async {
        let sent = Sent()
        let model = makeCertificateModel(home: .clientCertificateRequired, sent: sent)
        _ = await signIn(model, copies: false)
        #expect(model.error == .clientCertificateRequired(serverName: "Test Server"))
        #expect(sent.logins.isEmpty)
    }

    /// Only what the user imported since the app keeps the file can be copied.
    @Test func aCertificateThatCannotBeCopiedIsNotAskedAbout() async {
        let sent = Sent()
        let model = makeCertificateModel(hasMaterial: false, home: .clientCertificateRequired, sent: sent)
        await model.signIn(to: makeServer(clientCertificate: certificate))
        #expect(model.certificateQuestion == nil)
        #expect(model.error == .clientCertificateMissing(serverName: "Test Server"))
    }

    @Test func anAppleTVThatTakesNoneHasToBeUpdated() async {
        let sent = Sent()
        let model = makeCertificateModel(takesCertificate: false, home: .clientCertificateRequired, sent: sent)
        await model.signIn(to: makeServer(clientCertificate: certificate))
        #expect(model.error == .updateRequired)
        #expect(sent.grants.isEmpty)
    }

    /// Nobody is left to answer.
    @Test func closingTheSheetAnswersTheQuestion() async {
        let sent = Sent()
        let model = makeCertificateModel(sent: sent)
        let server = makeServer(clientCertificate: certificate)
        var isOver = false
        let signIn = Task {
            await model.signIn(to: server)
            isOver = true
        }
        defer { signIn.cancel() }
        let isAsked = await LoadTolerantDeadline.waitUntil { model.certificateQuestion != nil }
        #expect(isAsked)
        model.isShown = false
        let hasEnded = await LoadTolerantDeadline.waitUntil { isOver }
        #expect(hasEnded)
        #expect(model.certificateQuestion == nil)
        #expect(model.state == .ready)
        #expect(sent.logins.isEmpty)
    }

    // MARK: - An address that is entered

    @Test func signsInAtAnAddressThatIsEntered() async throws {
        let sent = Sent()
        let model = makeModel(answers: ["http://10.0.0.5:8123": .found], sent: sent)
        try await model.signIn(toAddress: #require(URL(string: "http://10.0.0.5:8123/lovelace/0")))
        #expect(model.state == .signedIn)
        #expect(sent.logins == ["http://10.0.0.5:8123"])
        let grant = try #require(sent.grants.first)
        #expect(grant.serverName == "10.0.0.5")
        #expect(grant.serverURLs.map(\.absoluteString) == ["http://10.0.0.5:8123"])
    }

    @Test func anAddressWithoutASchemeIsTriedWithBoth() async throws {
        let sent = Sent()
        let model = makeModel(answers: ["http://homeassistant.local:8123": .found], sent: sent)
        try await model.signIn(toAddress: #require(URL(string: "homeassistant.local:8123")))
        #expect(model.state == .signedIn)
        #expect(sent.logins == ["http://homeassistant.local:8123"])
        let secure = try AppleTVSignInModel.candidates(for: #require(URL(string: "10.0.0.5")))
        #expect(secure.map(\.absoluteString) == ["https://10.0.0.5", "http://10.0.0.5"])
    }

    @Test func saysWhatIsWrongWithAnAddress() async throws {
        let sent = Sent()
        let model = makeModel(answers: [Self.away: .clientCertificateRequired], sent: sent)
        try await model.signIn(toAddress: #require(URL(string: Self.home)))
        #expect(model.error == .notFound(address: Self.home))
        try await model.signIn(toAddress: #require(URL(string: Self.away)))
        #expect(model.error == .clientCertificateRequired(serverName: "external.example.com"))
        try await model.signIn(toAddress: #require(URL(string: "http:")))
        #expect(model.error == .notFound(address: "http:"))
        #expect(model.state == .ready)
        #expect(sent.logins.isEmpty)
    }
}
