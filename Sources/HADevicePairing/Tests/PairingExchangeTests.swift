import Foundation
@testable import HADevicePairing
import Network
import Testing

/// Both sides, over a real connection on this machine.
struct PairingExchangeTests {
    private actor Grants {
        private(set) var received: [PairingGrant] = []
        func add(_ grant: PairingGrant) -> Int {
            received.append(grant)
            return received.count
        }
    }

    private let grant = PairingGrant(
        serverName: "Demo",
        serverURLs: [URL(string: "http://192.168.1.2:8123")!, URL(string: "https://demo.ui.nabu.casa")!],
        authorizationCode: "abc123",
        clientID: "https://home-assistant.io/iOS"
    )

    private func receiver(_ handler: @escaping PairingReceiver.Handler) -> PairingReceiver {
        PairingReceiver(deviceName: "Test TV", hosts: { ["127.0.0.1"] }, handler: handler)
    }

    @Test func handsTheGrantOver() async throws {
        let grants = Grants()
        let receiver = receiver { grant in
            _ = await grants.add(grant)
            return .signedIn
        }
        defer { receiver.stop() }
        let offer = try await receiver.start()
        #expect(offer.port != 0)
        let reply = try await PairingSender(offer: offer).send(grant)
        #expect(reply == .signedIn)
        let received = await grants.received
        #expect(received == [grant])
    }

    /// One with a whole chain is tens of kilobytes.
    @Test func handsACertificateOver() async throws {
        let grants = Grants()
        let receiver = receiver { grant in
            _ = await grants.add(grant)
            return .certificateUnusable
        }
        defer { receiver.stop() }
        let offer = try await receiver.start()
        #expect(offer.takesCertificate)
        let certificate = PairingCertificate(pkcs12: Data(repeating: 7, count: 60000), password: "secret")
        let reply = try await PairingSender(offer: offer).send(PairingGrant(
            serverName: grant.serverName,
            serverURLs: grant.serverURLs,
            authorizationCode: grant.authorizationCode,
            clientID: grant.clientID,
            certificate: certificate
        ))
        #expect(reply == .certificateUnusable)
        let received = await grants.received
        #expect(received.first?.certificate == certificate)
        #expect(!"\(certificate)".contains("secret"))
        #expect(!String(reflecting: received).contains("secret"))
    }

    /// From a phone that knows of no certificates.
    @Test func aGrantWithoutACertificateIsRead() throws {
        let json = #"{"serverName":"Demo","serverURLs":["http://192.168.1.2"],"authorizationCode":"a","clientID":"b"}"#
        let grant = try JSONDecoder().decode(PairingGrant.self, from: Data(json.utf8))
        #expect(grant.certificate == nil)
    }

    @Test func canBeTriedAgainAfterARefusal() async throws {
        let grants = Grants()
        let receiver = receiver { grant in
            await grants.add(grant) == 1 ? .refused : .signedIn
        }
        defer { receiver.stop() }
        let sender = try await PairingSender(offer: receiver.start())
        let first = try await sender.send(grant)
        let second = try await sender.send(grant)
        #expect(first == .refused)
        #expect(second == .signedIn)
    }

    @Test func takesOneSignInOnly() async throws {
        let grants = Grants()
        let receiver = receiver { grant in
            _ = await grants.add(grant)
            return .signedIn
        }
        defer { receiver.stop() }
        let sender = try await PairingSender(offer: receiver.start())
        _ = try await sender.send(grant)
        await #expect(throws: PairingError.unreachable) { try await sender.send(grant) }
        let count = await grants.received.count
        #expect(count == 1)
    }

    @Test func ignoresAPhoneThatScannedAnotherCode() async throws {
        let grants = Grants()
        let receiver = receiver { grant in
            _ = await grants.add(grant)
            return .signedIn
        }
        defer { receiver.stop() }
        let offer = try await receiver.start()
        let stale = PairingOffer(
            deviceName: offer.deviceName,
            hosts: offer.hosts,
            port: offer.port,
            publicKey: offer.publicKey,
            sessionID: Data(repeating: 1, count: 16)
        )
        await #expect(throws: PairingError.unreachable) { try await PairingSender(offer: stale).send(grant) }
        // The code on the screen still works.
        let reply = try await PairingSender(offer: offer).send(grant)
        #expect(reply == .signedIn)
        let count = await grants.received.count
        #expect(count == 1)
    }

    @Test func saysWhenTheTVIsNotThere() async throws {
        let receiver = receiver { _ in .signedIn }
        let offer = try await receiver.start()
        receiver.stop()
        let sender = PairingSender(offer: offer, connectTimeout: .seconds(1))
        await #expect(throws: PairingError.unreachable) { try await sender.send(grant) }
    }

    @Test func needsALocalNetwork() async {
        let receiver = PairingReceiver(deviceName: "Test TV", hosts: { [] }, handler: { _ in .signedIn })
        await #expect(throws: PairingError.noLocalNetwork) { try await receiver.start() }
    }
}
