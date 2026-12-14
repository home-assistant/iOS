import Foundation
import GRDB
import PromiseKit
@testable import Shared
import SharedTesting
import Testing
import WatchConnectivity

/// `updateComplications(passively:)` with a paired watch: legacy complications that carry templates
/// are sent to the server for rendering, and nothing is sent when none do.
@Suite(.sharedState)
struct HomeAssistantAPIUpdateComplicationsTests {
    private final class Handle: WCTransferHandle {}

    private final class PairedSession: WCSessionProtocol {
        var delegateProxy: WCSessionDelegate?
        var activationStateProxy: WCSessionActivationState = .activated
        var isReachableProxy = false
        var hasContentPendingProxy = false
        var applicationContextProxy: [String: Any] = [:]
        var receivedApplicationContextProxy: [String: Any] = [:]
        var outstandingUserInfoTransfersProxy: [[String: Any]] = []
        var isPairedProxy = true
        var isWatchAppInstalledProxy = true
        var isComplicationEnabledProxy = false
        var remainingComplicationUserInfoTransfersProxy = 0
        var watchDirectoryURLProxy: URL?

        func activateProxy() {}
        func sendMessageProxy(
            _ message: [String: Any],
            replyHandler: (([String: Any]) -> Void)?,
            errorHandler: ((Error) -> Void)?
        ) {}
        func updateApplicationContextProxy(_ applicationContext: [String: Any]) throws {}
        func transferUserInfoProxy(_ userInfo: [String: Any]) -> WCTransferHandle { Handle() }
        func transferFileProxy(_ file: URL, metadata: [String: Any]?) -> WCTransferHandle { Handle() }
        func transferCurrentComplicationUserInfoProxy(_ userInfo: [String: Any]) -> WCTransferHandle { Handle() }
    }

    private final class Sent {
        var requests: [(WebhookResponseIdentifier, WebhookRequest)] = []
    }

    private func pairedManager() -> WatchConnectivityManager {
        let manager = WatchConnectivityManager(session: PairedSession())
        manager.notifyWatchState()
        return manager
    }

    private func withComplications(
        _ complications: (Server) -> [WatchComplication],
        _ body: (HomeAssistantAPI, Sent) async throws -> Void
    ) async throws {
        let database = try DatabaseQueue()
        try database.createSchemaWithPrivateDefaults()
        Current.database = { database }

        let sent = Sent()
        let webhooks = FakeWebhookManager()
        webhooks.sendRequestHandler = { identifier, _, request, seal in
            sent.requests.append((identifier, request))
            seal.fulfill(())
        }
        let previousWebhooks = Current.webhooks
        Current.webhooks = webhooks
        defer { Current.webhooks = previousWebhooks }

        let api = HomeAssistantAPI(server: .fake())
        for complication in complications(api.server) {
            try complication.save()
        }
        try await body(api, sent)
    }

    private func complication(_ identifier: String, server: Server, text: String) -> WatchComplication {
        var complication = WatchComplication(
            identifier: identifier,
            serverIdentifier: server.identifier.rawValue,
            family: .extraLarge,
            template: .ExtraLargeColumnsText
        )
        complication.Data = ["textAreas": ["Row1Column1": ["text": text, "color": "#ffffffff"]]]
        return complication
    }

    @Test func templatesAreSentForRendering() async throws {
        try await withComplications({ server in
            [complication("c1", server: server, text: "{{ states('sensor.one') }}")]
        }) { api, sent in
            try await api.updateComplications(passively: false, using: pairedManager()).asyncValue()

            #expect(sent.requests.count == 1)
            #expect(sent.requests.first?.0 == .updateComplications)
            #expect(sent.requests.first?.1.type == "render_template")
        }
    }

    @Test func complicationsWithoutTemplatesSendNothing() async throws {
        try await withComplications({ server in
            [complication("c1", server: server, text: "static")]
        }) { api, sent in
            try await api.updateComplications(passively: false, using: pairedManager()).asyncValue()

            #expect(sent.requests.isEmpty)
        }
    }
}
