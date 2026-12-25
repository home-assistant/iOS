import Foundation
@testable import HADevicePairing
import Testing

struct PairingOfferTests {
    private let offer = PairingOffer(
        deviceName: "Living Room & co",
        hosts: ["192.168.1.20", "fd00::12"],
        port: 51234,
        publicKey: Data((0 ..< 32).map { UInt8($0 * 7) }),
        sessionID: Data((0 ..< 16).map { UInt8(255 - $0) })
    )

    private func url(_ change: (inout [URLQueryItem]) -> Void) throws -> URL {
        let url = try #require(offer.url)
        let (page, fields) = try parts(of: url)
        var components = URLComponents()
        components.percentEncodedQuery = fields
        var items = components.queryItems ?? []
        change(&items)
        components.queryItems = items
        return try #require(URL(string: "\(page)#pair-device?\(components.percentEncodedQuery ?? "")"))
    }

    private func parts(of url: URL) throws -> (page: String, fields: String) {
        let parts = url.absoluteString.components(separatedBy: "#pair-device?")
        try #require(parts.count == 2)
        return (parts[0], parts[1])
    }

    @Test func readsBackWhatItWrote() throws {
        let url = try #require(offer.url)
        #expect(PairingOffer.isOffer(url))
        let read = try PairingOffer(url: url)
        #expect(read == offer)
    }

    /// A TV from before it could be sent a client certificate says nothing of it.
    @Test func saysWhetherItTakesACertificate() throws {
        let plain = try #require(offer.url)
        #expect(!plain.absoluteString.contains("c=1"))
        let older = try PairingOffer(url: plain)
        #expect(!older.takesCertificate)
        let taking = PairingOffer(
            deviceName: offer.deviceName,
            hosts: offer.hosts,
            port: offer.port,
            publicKey: offer.publicKey,
            sessionID: offer.sessionID,
            takesCertificate: true
        )
        let read = try PairingOffer(url: #require(taking.url))
        #expect(read == taking)
        #expect(read.takesCertificate)
    }

    /// The page gets the app for a phone without it. The website is sent the page's address and nothing
    /// of the offer, which is all after the `#`.
    @Test func leadsToTheAppAndTellsTheWebsiteNothing() throws {
        let url = try #require(offer.url)
        let (page, _) = try parts(of: url)
        #expect(page == "https://www.home-assistant.io/get-mobile-app")
        #expect(url.query == nil)
    }

    @Test(arguments: [
        "homeassistant://navigate/lovelace", "https://www.home-assistant.io/get-mobile-app",
        "https://www.home-assistant.io/get-mobile-app#other", "https://example.com/get-mobile-app#pair-device?v=1",
        "https://www.home-assistant.io/ios/#pair-device?v=1",
        "http://www.home-assistant.io/get-mobile-app#pair-device?v=1",
    ])
    func refusesAnotherLink(text: String) throws {
        let url = try #require(URL(string: text))
        #expect(!PairingOffer.isOffer(url))
        #expect(throws: PairingError.invalidOffer) { try PairingOffer(url: url) }
    }

    @Test func aBrokenOfferIsStillOne() throws {
        let url = try #require(URL(string: "https://www.home-assistant.io/get-mobile-app/#pair-device?v=1"))
        #expect(PairingOffer.isOffer(url))
        #expect(throws: PairingError.invalidOffer) { try PairingOffer(url: url) }
    }

    @Test func refusesANewerVersion() throws {
        let newer = try url { items in
            items.removeAll { $0.name == "v" }
            items.append(URLQueryItem(name: "v", value: "2"))
        }
        #expect(throws: PairingError.unsupportedVersion) { try PairingOffer(url: newer) }
    }

    @Test(arguments: ["8.8.8.8", "example.com", "homeassistant.local", "2001:4860:4860::8888", "172.32.0.1"])
    func refusesToLeaveTheLocalNetwork(host: String) throws {
        let elsewhere = try url { items in
            items.removeAll { $0.name == "h" }
            items.append(URLQueryItem(name: "h", value: host))
        }
        #expect(throws: PairingError.invalidOffer) { try PairingOffer(url: elsewhere) }
    }

    @Test func dropsOnlyTheAddressesOutsideTheLocalNetwork() throws {
        let mixed = try url { $0.insert(URLQueryItem(name: "h", value: "8.8.8.8"), at: 0) }
        let read = try PairingOffer(url: mixed)
        #expect(read.hosts == offer.hosts)
    }

    @Test(arguments: ["k", "s", "p", "h", "v"])
    func refusesALinkWithSomethingMissing(field: String) throws {
        let incomplete = try url { items in items.removeAll { $0.name == field } }
        #expect(throws: PairingError.invalidOffer) { try PairingOffer(url: incomplete) }
    }

    @Test func refusesAKeyOfTheWrongLength() throws {
        let short = try url { items in
            items.removeAll { $0.name == "k" }
            items.append(URLQueryItem(name: "k", value: "AAAA"))
        }
        #expect(throws: PairingError.invalidOffer) { try PairingOffer(url: short) }
    }
}
