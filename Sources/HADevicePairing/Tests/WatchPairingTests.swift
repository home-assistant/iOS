import Foundation
@testable import HADevicePairing
import Testing

struct WatchPairingTests {
    private let grant = WatchPairingGrant(serverID: "home", serverName: "Home", authorizationCode: "abc123")

    @Test func oneOfferTakesAGrantForEachServer() async throws {
        let receiver = WatchPairingReceiver()
        let sender = WatchPairingSender(offer: receiver.offer)
        for id in ["home", "beach"] {
            let grant = WatchPairingGrant(serverID: id, serverName: id, authorizationCode: "code-\(id)")
            let reply = try await sender.send(grant) { message in
                #expect(!String(decoding: message, as: UTF8.self).contains("code-"))
                return try await receiver.answer(message) { $0 == grant ? .signedIn : .refused }
            }
            #expect(reply == .signedIn)
        }
    }

    @Test func theCodeOfAnotherWatchIsNotAnswered() async throws {
        let other = WatchPairingReceiver()
        await #expect(throws: PairingError.invalidMessage) {
            try await WatchPairingSender(offer: WatchPairingReceiver().offer).send(grant) { message in
                try await other.answer(message) { _ in .signedIn }
            }
        }
    }

    @Test func somethingElseIsNotAnswered() async {
        await #expect(throws: PairingError.invalidMessage) {
            try await WatchPairingReceiver().answer(Data("hello".utf8)) { _ in .signedIn }
        }
    }

    @Test func aMessageOfANewerAppIsRefused() async throws {
        let message = try JSONEncoder().encode(PairingEnvelope(version: 2, publicKey: Data(), sealedGrant: Data()))
        await #expect(throws: PairingError.unsupportedVersion) {
            try await WatchPairingReceiver().answer(message) { _ in .signedIn }
        }
    }

    @Test func anAnswerThePhoneSentItselfIsNotTaken() async {
        await #expect(throws: PairingError.invalidMessage) {
            try await WatchPairingSender(offer: WatchPairingReceiver().offer).send(grant) { $0 }
        }
    }

    @Test func theLinksOfATVAndAWatchAreToldApart() throws {
        let link = try #require(WatchPairingReceiver().offer.url)
        #expect(WatchPairingOffer.isOffer(link))
        #expect(!PairingOffer.isOffer(link))
        let television = try #require(URL(string: "https://www.home-assistant.io/get-mobile-app#pair-device?v=1"))
        #expect(!WatchPairingOffer.isOffer(television))
        #expect(throws: PairingError.invalidOffer) { try WatchPairingOffer(url: television) }
    }

    @Test(arguments: [
        ("v=2", PairingError.unsupportedVersion), ("", .invalidOffer), ("v=1", .invalidOffer),
        ("v=1&k=AAAA&s=AAAA", .invalidOffer),
    ])
    func aLinkThatCannotBeReadIsRefused(fields: String, error: PairingError) throws {
        let link = try #require(URL(string: "https://www.home-assistant.io/get-mobile-app#pair-watch?\(fields)"))
        #expect(WatchPairingOffer.isOffer(link))
        #expect(throws: error) { try WatchPairingOffer(url: link) }
    }

    private actor Watch {
        private var replies: [PairingReply]
        private(set) var signIns = 0

        init(_ replies: [PairingReply]) {
            self.replies = replies
        }

        func signIn() -> PairingReply {
            signIns += 1
            return replies.removeFirst()
        }
    }

    private func grant(_ code: String) -> WatchPairingGrant {
        WatchPairingGrant(serverID: "home", serverName: "Home", authorizationCode: code)
    }

    /// The code works once, and an answer that was lost is asked for with the same one.
    @Test(arguments: [PairingReply.signedIn, .refused])
    func aCodeIsUsedOnce(reply: PairingReply) async throws {
        let watch = Watch([reply, .serverUnreachable])
        let answers = WatchPairingAnswers()
        async let first = answers.reply(to: grant("code"), isWaiting: true) { _ in await watch.signIn() }
        async let second = answers.reply(to: grant("code"), isWaiting: true) { _ in await watch.signIn() }
        let both = try await [first, second]
        #expect(both == [reply, reply])
        // The watch closes its screen once it is signed in, and the phone may not know yet.
        let later = try await answers.reply(to: grant("code"), isWaiting: false) { _ in await watch.signIn() }
        #expect(later == reply)
        let signIns = await watch.signIns
        #expect(signIns == 1)
        let other = try await answers.reply(to: grant("other"), isWaiting: true) { _ in await watch.signIn() }
        #expect(other == .serverUnreachable)
    }

    @Test func aServerThatWasNotReachedIsTriedAgain() async throws {
        let watch = Watch([.serverUnreachable, .signedIn])
        let answers = WatchPairingAnswers()
        let first = try await answers.reply(to: grant("code"), isWaiting: true) { _ in await watch.signIn() }
        #expect(first == .serverUnreachable)
        let second = try await answers.reply(to: grant("code"), isWaiting: true) { _ in await watch.signIn() }
        #expect(second == .signedIn)
    }

    @Test func aWatchThatIsNotWaitingTakesNothingNew() async throws {
        let watch = Watch([.signedIn])
        let answers = WatchPairingAnswers()
        let receiver = WatchPairingReceiver()
        await #expect(throws: WatchPairingAnswers.NotWaiting.self) {
            try await WatchPairingSender(offer: receiver.offer).send(grant("code")) { message in
                try await receiver.answer(message) { grant in
                    try await answers.reply(to: grant, isWaiting: false) { _ in await watch.signIn() }
                }
            }
        }
        let signIns = await watch.signIns
        #expect(signIns == 0)
    }
}
