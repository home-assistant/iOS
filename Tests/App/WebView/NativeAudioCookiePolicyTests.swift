import Foundation
@testable import HomeAssistant
import Testing

struct NativeAudioCookiePolicyTests {
    private func cookie(
        domain: String = "media.example", path: String = "/api",
        expires: Date? = nil, secure: Bool = true
    ) throws -> HTTPCookie {
        var properties: [HTTPCookiePropertyKey: Any] = [
            .name: "session", .value: "test-only", .domain: domain, .path: path,
        ]
        if secure { properties[.secure] = "TRUE" }
        if let expires { properties[.expires] = expires }
        return try #require(HTTPCookie(properties: properties))
    }

    @Test func onlyHandsOffCookiesToTheSameOrigin() throws {
        let source = try #require(NativeAudioOrigin(url: URL(string: "https://media.example")!))
        let cookies = try [cookie()]
        for target in [
            "https://other.example/api/song", "https://media.example:8443/api/song",
            "http://media.example/api/song",
        ] {
            #expect(NativeAudioCookiePolicy.cookies(cookies, for: URL(string: target)!, source: source).isEmpty)
        }
        let included = NativeAudioCookiePolicy.cookies(
            cookies, for: URL(string: "https://media.example/api/song")!, source: source
        )
        #expect(included.count == 1)
    }

    @Test func enforcesDomainPathBoundaryAndExpiration() throws {
        let url = URL(string: "https://media.example/api/song")!
        let source = try #require(NativeAudioOrigin(url: url))
        let now = Date(timeIntervalSince1970: 100)
        let candidates = try [
            cookie(), cookie(domain: "other.example"), cookie(path: "/ap"),
            cookie(expires: now.addingTimeInterval(-1)),
        ]
        let included = NativeAudioCookiePolicy.cookies(candidates, for: url, source: source, now: now)
        #expect(included.count == 1)
        #expect(included.first?.path == "/api")
    }

    @Test func normalizesWebKitDefaultPortsButKeepsDistinctOriginsSeparate() throws {
        let implicit = try #require(NativeAudioOrigin(scheme: "HTTPS", host: "MEDIA.EXAMPLE", port: 0))
        let explicit = try #require(NativeAudioOrigin(url: URL(string: "https://media.example:443/a")!))
        let alternate = try #require(NativeAudioOrigin(url: URL(string: "https://media.example:8443/a")!))
        #expect(implicit == explicit)
        #expect(implicit != alternate)
        #expect(NativeAudioOrigin(scheme: "file", host: "media.example", port: nil) == nil)
    }
}
