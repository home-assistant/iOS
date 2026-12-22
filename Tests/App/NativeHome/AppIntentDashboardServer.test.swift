import Foundation
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// Each of the dashboards' questions is put to the server by the App Intent for it, and its JSON
/// reply read back.
///
/// `.sharedState`: installs a server in `Current`.
@Suite(.sharedState)
@MainActor
struct AppIntentDashboardServerTests {
    private static let questions: [(DashboardServerQuestion, String)] = [
        (.config, "get_config"),
        (.currentUser, "auth/current_user"),
        (.areas, "config/area_registry/list"),
        (.floors, "config/floor_registry/list"),
        (.devices, "config/device_registry/list"),
        (.entities, "config/entity_registry/list_for_display"),
        (.panels, "get_panels"),
        (.entityIcons, "frontend/get_icons"),
        (.energyPreferences, "energy/get_prefs"),
        (.themes, "frontend/get_themes"),
        (.commonControls, "usage_prediction/common_control"),
        (.entityOrder, "get_states"),
        (.frontendUserData(.theme), "frontend/get_user_data"),
        (.frontendSystemData(.home), "frontend/get_system_data"),
        (.translations(language: "nl", category: .entity), "frontend/get_translations"),
        (
            .integrationTranslations(language: "nl", category: .config, integrations: ["hue"]),
            "frontend/get_translations"
        ),
        (.dashboardConfiguration(urlPath: "rooms"), "lovelace/config"),
        (.repairs, "repairs/list_issues"),
    ]

    @Test func everyQuestionIsSentByItsCommandAndAnswered() async throws {
        let stub = NativeHomeServerStub()
        let asker = AppIntentDashboardServer(serverId: stub.server.identifier.rawValue)
        for (question, command) in Self.questions {
            stub.replies[command] = stub.replies[command] ?? HAData(value: ["answered": command])
            let answer = await asker.answer(to: question)
            #expect(answer != nil, "\(question)")
            #expect(stub.connection.sentCommands.last == command, "\(question)")
        }
        let sent = stub.connection.sent
        let translations = try #require(sent.last { $0.type.command == "frontend/get_translations" })
        #expect(translations.data["integration"] as? [String] == ["hue"])
        let dashboard = try #require(sent.first { $0.type.command == "lovelace/config" })
        #expect(dashboard.data["url_path"] as? String == "rooms")
    }

    @Test func aRefusedQuestionHasNoAnswer() async {
        let stub = NativeHomeServerStub()
        stub.failing = ["get_config"]
        let answer = await AppIntentDashboardServer(serverId: stub.server.identifier.rawValue).answer(to: .config)
        #expect(answer == nil)
    }

    @Test func aServerTheAppDoesNotHaveHasNoAnswer() async {
        _ = NativeHomeServerStub()
        let answer = await AppIntentDashboardServer(serverId: "gone").answer(to: .areas)
        #expect(answer == nil)
    }
}
