import Foundation
import HADashboardUIKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// Where an add-on's interface is served and the session that lets a web view load it: through the
/// dedicated commands, through the Supervisor's API on servers from before them, and keeping the
/// session from last time alive.
///
/// `.isolatedEnvironment`: each test installs a stub server of its own in its own `Current`.
@Suite(.isolatedEnvironment)
@MainActor
struct AppIntentServerAPIIngressTests {
    @Test func theDedicatedCommandsGiveTheAddressAndANewSession() async throws {
        let stub = NativeHomeStubServer.install { request in
            switch request.type.command {
            case "supervisor/ingress/info": HAData(value: ["ingress_url": "/api/hassio_ingress/abc/"])
            case "supervisor/ingress/session": HAData(value: ["session": "new"])
            default: nil
            }
        }

        let reply = try await AppIntentServerAPI.addonIngress(slug: "grafana", session: nil, on: stub.server)

        let value = try #require(HADashboardValue(jsonText: reply))
        #expect(value["url"]?.stringValue == "/api/hassio_ingress/abc/")
        #expect(value["session"]?.stringValue == "new")
        #expect(stub.sent("supervisor/ingress/info").first?.data["slug"] as? String == "grafana")
        #expect(stub.sent("supervisor/ingress/validate_session").isEmpty)
    }

    @Test func aSessionStillValidIsKept() async throws {
        let stub = NativeHomeStubServer.install { request in
            switch request.type.command {
            case "supervisor/ingress/info": HAData(value: ["ingress_url": "/api/hassio_ingress/abc/"])
            case "supervisor/ingress/validate_session": HAData(value: [String: Any]())
            default: nil
            }
        }

        let reply = try await AppIntentServerAPI.addonIngress(slug: "grafana", session: "kept", on: stub.server)

        #expect(HADashboardValue(jsonText: reply)?["session"]?.stringValue == "kept")
        #expect(stub.sent("supervisor/ingress/session").isEmpty)
    }

    @Test func aServerFromBeforeTheCommandsIsAskedThroughTheSupervisor() async throws {
        let stub = NativeHomeStubServer.install { request in
            guard request.type.command == "supervisor/api" else {
                return nil
            }
            switch request.data["endpoint"] as? String {
            case "/addons/grafana/info": return HAData(value: ["ingress_url": "/api/hassio_ingress/old/"])
            case "/ingress/session": return HAData(value: ["session": "legacy"])
            default: return nil
            }
        }

        let reply = try await AppIntentServerAPI.addonIngress(slug: "grafana", session: "expired", on: stub.server)

        let value = try #require(HADashboardValue(jsonText: reply))
        #expect(value["url"]?.stringValue == "/api/hassio_ingress/old/")
        #expect(value["session"]?.stringValue == "legacy")
        let endpoints = stub.sent("supervisor/api").compactMap { $0.data["endpoint"] as? String }
        #expect(endpoints.contains("/ingress/validate_session"))
    }

    @Test func aSessionTheSupervisorStillKnowsIsKept() async throws {
        let stub = NativeHomeStubServer.install { request in
            switch (request.type.command, request.data["endpoint"] as? String) {
            case ("supervisor/ingress/info", _): HAData(value: ["ingress_url": "/api/hassio_ingress/abc/"])
            case ("supervisor/api", "/ingress/validate_session"): HAData(value: [String: Any]())
            default: nil
            }
        }

        let reply = try await AppIntentServerAPI.addonIngress(slug: "grafana", session: "kept", on: stub.server)

        #expect(HADashboardValue(jsonText: reply)?["session"]?.stringValue == "kept")
    }

    @Test func anAddOnWithoutAnInterfaceFails() async throws {
        let stub = NativeHomeStubServer.install { request in
            request.type.command == "supervisor/ingress/info" ? HAData(value: ["ingress_url": ""]) : nil
        }

        await #expect(throws: (any Error).self) {
            try await AppIntentServerAPI.addonIngress(slug: "grafana", session: nil, on: stub.server)
        }
    }

    @Test func theIntentHandsTheReplyBack() async throws {
        let stub = NativeHomeStubServer.install { request in
            switch request.type.command {
            case "supervisor/ingress/info": HAData(value: ["ingress_url": "/api/hassio_ingress/abc/"])
            case "supervisor/ingress/session": HAData(value: ["session": "new"])
            default: nil
            }
        }
        _ = GetAddonIngressAppIntent()

        let reply = try await GetAddonIngressAppIntent(
            serverId: stub.server.identifier.rawValue,
            slug: "grafana",
            session: nil
        )
        .perform().value

        #expect(HADashboardValue(jsonText: reply)?["session"]?.stringValue == "new")
        let client = DashboardServerClient(server: stub.server)
        let ingress = try await #require(client.addonIngress(slug: "grafana", session: nil))
        #expect(ingress.path == "/api/hassio_ingress/abc/")
        #expect(ingress.session == "new")
    }

    @Test func aRefusedAddOnIsNoInterface() async {
        let stub = NativeHomeStubServer.install { _ in nil }

        let ingress = await DashboardServerClient(server: stub.server).addonIngress(slug: "grafana", session: nil)

        #expect(ingress == nil)
    }
}
