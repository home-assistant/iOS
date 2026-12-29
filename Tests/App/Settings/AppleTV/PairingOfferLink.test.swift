import Foundation
import HADevicePairing
@testable import HomeAssistant
@testable import Shared
import Testing

struct PairingOfferLinkTests {
    private func link(name: String = "Bedroom") throws -> String {
        let offer = PairingOffer(
            deviceName: name,
            hosts: ["192.168.1.20"],
            port: 5000,
            publicKey: Data(repeating: 1, count: 32),
            sessionID: Data(repeating: 2, count: 16)
        )
        return try #require(offer.url).absoluteString
    }

    @Test func readsTheCodeOfAnAppleTV() throws {
        let offer = try PairingOffer(link: link())
        #expect(offer.displayName == "Bedroom")
    }

    @Test func anAppleTVWithNoNameIsAnAppleTV() throws {
        let offer = try PairingOffer(link: link(name: ""))
        #expect(offer.displayName == L10n.Settings.AppleTv.unnamedDevice)
    }

    @Test(arguments: ["https://example.com", "hello", "", "homeassistant://navigate/lovelace"])
    func refusesAnyOtherCode(text: String) {
        #expect(throws: AppleTVSignInError.invalidCode) { try PairingOffer(link: text) }
    }

    @Test func aNewerCodeAsksForAnUpdate() throws {
        let newer = try link().replacingOccurrences(of: "v=1", with: "v=9")
        #expect(throws: AppleTVSignInError.updateRequired) { try PairingOffer(link: newer) }
    }

    @Test(arguments: [
        AppleTVSignInError.invalidCode, .updateRequired, .notFound(address: "a"),
        .clientCertificateMissing(serverName: "a"), .clientCertificateUnusable, .unreachable, .refused,
        .clientCertificateRequired(serverName: "Home"), .serverUnreachable(serverName: "Home"),
    ])
    func everyErrorIsSaid(error: AppleTVSignInError) throws {
        let text = try #require(error.errorDescription)
        #expect(!text.isEmpty)
        #expect(!text.contains("settings.apple_tv"))
    }

    @Test(arguments: [
        (PairingError.invalidOffer, AppleTVSignInError.invalidCode),
        (.unsupportedVersion, .updateRequired),
        (.noLocalNetwork, .unreachable),
        (.unreachable, .unreachable),
        (.invalidMessage, .unreachable),
    ])
    func aPairingErrorIsOneOfThem(error: PairingError, expected: AppleTVSignInError) {
        #expect(AppleTVSignInError(error) == expected)
    }
}
