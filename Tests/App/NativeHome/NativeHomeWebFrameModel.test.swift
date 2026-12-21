import Foundation
@testable import HomeAssistant
@testable import Shared
import Testing
import UIKit
import WebKit

/// The web view a page that stays a web page is loaded in: what it hands the server's credentials
/// to, what it adds to the page, the page's dialogs, and a load the page left behind.
@MainActor
struct NativeHomeWebFrameModelTests {
    private func model(_ source: NativeHomeWebSource = .address("https://grafana.example")) -> NativeHomeWebFrameModel {
        NativeHomeWebFrameModel(server: ServerFixture.standard, source: source, onOpenExternal: { _ in })
    }

    @Test(arguments: [
        ("ha.example", 443, true),
        ("HA.example", 443, true),
        ("homeassistant.local", 8123, true),
        ("homeassistant.local", 8080, false),
        ("grafana.example", 443, false),
    ])
    func onlyTheServerIsHandedItsCredentials(host: String, port: Int, isServer: Bool) throws {
        let serverURLs = try [
            #require(URL(string: "https://ha.example")),
            #require(URL(string: "http://homeassistant.local:8123")),
        ]
        let space = URLProtectionSpace(
            host: host,
            port: port,
            protocol: "https",
            realm: nil,
            authenticationMethod: NSURLAuthenticationMethodClientCertificate
        )
        #expect(NativeHomeWebFrameModel.isServer(space, serverURLs: serverURLs) == isServer)
    }

    @Test func anAddOnsCopyButtonsReachTheClipboard() {
        let scripts = model().webView.configuration.userContentController.userScripts
        #expect(scripts.contains { $0.source == ClipboardWriteMessageHandler.userScript.source })
    }

    @Test func thePagesDialogsAskAsTheFrontendsDo() {
        var confirmed: [Bool] = []
        let confirm = NativeHomeWebFrameModel.confirm(
            message: "Delete?",
            completion: JavaScriptPanelCompletion(fallback: false) { confirmed.append($0) }
        )
        #expect(confirm.message == "Delete?")
        #expect(confirm.actions.map(\.title) == [L10n.Alerts.Confirm.ok, L10n.Alerts.Confirm.cancel])
        #expect(confirm.actions.map(\.style) == [.default, .cancel])

        let prompt = NativeHomeWebFrameModel.prompt(
            "Name?",
            defaultText: "Kitchen",
            completion: JavaScriptPanelCompletion<String?>(fallback: nil) { _ in }
        )
        #expect(prompt.textFields?.first?.text == "Kitchen")
        #expect(prompt.actions.map(\.title) == [L10n.Alerts.Prompt.ok, L10n.Alerts.Prompt.cancel])

        let alert = NativeHomeWebFrameModel.alert(
            message: "Saved",
            completion: JavaScriptPanelCompletion<Void>(fallback: ()) {}
        )
        #expect(alert.actions.map(\.title) == [L10n.Alerts.Alert.ok])
    }

    /// The page left the screen while its load waited on the server: nothing is loaded behind it.
    @Test func aLoadThePageLeftBehindStops() async {
        let model = model()
        let load = Task { await model.load() }
        // The load is waiting on the server's address when the page goes.
        await Task.yield()
        model.stop()
        await load.value
        #expect(model.webView.url == nil)

        // Back on screen, the page loads.
        await model.load()
        #expect(model.webView.url?.host == "grafana.example")
        model.stop()
    }
}
