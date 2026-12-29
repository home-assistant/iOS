import Foundation
@testable import HomeAssistant
@testable import Shared
import Testing

/// The pages the native home shows in a web view: which addresses it loads, and the cookie an
/// add-on's interface is loaded under.
@MainActor
struct NativeHomeWebSourceTests {
    private let server = URL(string: "https://ha.example:8123")

    @Test func aPageUnderTheServerIsLoadedFromTheServersAddress() {
        #expect(
            NativeHomeWebSource.url(forAddress: "/local/plan.html", serverURL: server)?.absoluteString
                == "https://ha.example:8123/local/plan.html"
        )
        #expect(
            NativeHomeWebSource.url(forAddress: "/api/hassio_ingress/abc/", serverURL: server)?.absoluteString
                == "https://ha.example:8123/api/hassio_ingress/abc/"
        )
        // With no server to be under, there is nowhere to load it from.
        #expect(NativeHomeWebSource.url(forAddress: "/local/plan.html", serverURL: nil) == nil)
    }

    @Test func anotherSitesPageIsLoadedAsItIsWritten() {
        #expect(
            NativeHomeWebSource.url(forAddress: " https://grafana.example/d/1?kiosk ", serverURL: server)?
                .absoluteString == "https://grafana.example/d/1?kiosk"
        )
        #expect(NativeHomeWebSource.url(forAddress: "http://192.168.1.4:3000", serverURL: nil) != nil)
    }

    @Test(arguments: [
        "", "javascript:alert(1)", "file:///etc/passwd", "data:text/html,hi", "//evil.example/x", "grafana",
        "https://",
    ])
    func anythingButAPageOverHTTPIsNotShown(address: String) {
        #expect(NativeHomeWebSource.url(forAddress: address, serverURL: server) == nil)
    }

    @Test func aPanelIsShownFromWhatItNames() {
        #expect(DashboardWebPanel.webpage(url: "https://grafana.example").source == .address("https://grafana.example"))
        #expect(DashboardWebPanel.addon(slug: "core_ssh").source == .addon(slug: "core_ssh"))
    }

    @Test func anAddOnsSessionIsACookieUnderTheIngressPath() throws {
        let serverURL = try #require(server)
        let secure = try #require(NativeHomeWebFrameModel.sessionCookie("abc123", for: serverURL))
        #expect(secure.name == "ingress_session")
        #expect(secure.value == "abc123")
        #expect(secure.domain == "ha.example")
        #expect(secure.path == "/api/hassio_ingress/")
        #expect(secure.isSecure)
        #expect(secure.sameSitePolicy == .sameSiteStrict)

        let localURL = try #require(URL(string: "http://homeassistant.invalid:8123"))
        let plain = try #require(NativeHomeWebFrameModel.sessionCookie("abc123", for: localURL))
        #expect(!plain.isSecure)
    }
}
