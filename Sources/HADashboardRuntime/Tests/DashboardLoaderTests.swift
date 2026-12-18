import Foundation
@testable import HADashboardRuntime
import Testing

/// Which questions are put to the server, and what of the answers is kept.
struct DashboardLoaderTests {
    private typealias Key = DashboardServerData.Key

    /// A server that answers from a table, and remembers what it was asked.
    private final class Server: DashboardServerAsking, @unchecked Sendable {
        private let lock = NSLock()
        private var asked: [DashboardServerQuestion] = []
        let answers: [DashboardServerQuestion: HADashboardValue]

        init(_ answers: [DashboardServerQuestion: HADashboardValue]) {
            self.answers = answers
        }

        var questions: [DashboardServerQuestion] {
            lock.withLock { asked }
        }

        func answer(to question: DashboardServerQuestion) async -> HADashboardValue? {
            lock.withLock { asked.append(question) }
            return answers[question]
        }
    }

    @Test func onlyWhatIsReadOfTheServerAndTheUserIsKept() async {
        let server = Server([
            .config: [
                "components": ["light"], "state": "RUNNING", "time_zone": "Europe/Amsterdam",
                "latitude": 52.3, "location_name": "Home",
            ],
            .currentUser: ["id": "user-1", "name": "Bruno", "is_admin": true, "credentials": []],
        ])
        let responses = await DashboardLoader(server: server).serverResponses(over: [:])

        #expect(responses[Key.config]?["latitude"] == nil)
        #expect(responses[Key.config]?["time_zone"] == "Europe/Amsterdam")
        #expect(responses[Key.user] == ["id": "user-1", "name": "Bruno", "is_admin": true])
    }

    @Test func theRegistriesAndSettingsAreKeptByName() async throws {
        let server = Server([
            .areas: [["area_id": "kitchen"]],
            .entities: ["entities": []],
            .entityIcons: ["resources": ["hue": [:]]],
            .energyPreferences: ["energy_sources": []],
            .frontendSystemData(.home): ["value": ["hide_welcome_message": true]],
            .frontendUserData(.language): ["value": ["language": "nl"]],
            .translations(language: "nl", category: .entity): ["resources": ["a": "Aan"]],
            .translations(language: "nl", category: .title): ["resources": ["b": "Licht"]],
        ])
        let responses = try #require(await DashboardLoader(server: server).registryResponses(
            over: [Key.entityOrder: ["light.a"]],
            components: ["light"],
            fallbackLanguage: "en"
        ))

        #expect(responses[Key.areas] == [["area_id": "kitchen"]])
        #expect(responses[Key.platformIcons] == ["hue": [:]])
        #expect(responses[Key.systemData]?["home"] == ["hide_welcome_message": true])
        #expect(responses[Key.locale] == ["language": "nl"])
        #expect(responses[Key.translations] == ["a": "Aan", "b": "Licht"])
        // An answer that did not come leaves what there was.
        #expect(responses[Key.entityOrder] == ["light.a"])
        // A server without the energy integration is not asked about it.
        #expect(!server.questions.contains(.energyPreferences))
        #expect(responses[Key.energy] == nil)
    }

    @Test func withoutAreasAndEntitiesThereIsNoHome() async {
        let responses = await DashboardLoader(server: Server([.areas: []])).registryResponses(
            over: [:],
            components: [],
            fallbackLanguage: "en"
        )
        #expect(responses == nil)
    }

    @Test func theDashboardAtLovelaceIsTheOneWithoutAnAddress() async {
        let server = Server([
            .dashboardConfiguration(urlPath: nil): ["views": []],
            .dashboardConfiguration(urlPath: "garden"): ["title": "Garden"],
        ])
        let loader = DashboardLoader(server: server)

        #expect(await loader.dashboardConfiguration(urlPath: "lovelace") == ["views": []])
        #expect(await loader.dashboardConfiguration(urlPath: "garden") == ["title": "Garden"])
    }

    @Test func repairsSetAsideAreNotCounted() async {
        let server = Server([.repairs: ["issues": [["ignored": false], ["ignored": true], [:]]]])
        #expect(await DashboardLoader(server: server).activeRepairsCount() == 2)
        #expect(await DashboardLoader(server: Server([:])).activeRepairsCount() == nil)
    }

    @Test func theThemesAndTheUsersChoiceAreKeptAndRead() async throws {
        let server = Server([
            .areas: [],
            .entities: ["entities": []],
            .themes: ["themes": ["Ocean": ["primary-color": "#0b5394"]], "default_theme": "Ocean"],
            .frontendUserData(.theme): ["value": ["theme": "Ocean", "dark": true]],
        ])
        let responses = try #require(await DashboardLoader(server: server).registryResponses(
            over: [:],
            components: [],
            fallbackLanguage: "en"
        ))
        var data = DashboardServerData()
        data.applyRegistries(responses)
        #expect(data.themes.defaultTheme == "Ocean")
        #expect(data.themes.themes["Ocean"]?.variables == ["primary-color": "#0b5394"])
        #expect(data.themeSettings == ThemeSettings(theme: "Ocean", dark: true))
    }
}
