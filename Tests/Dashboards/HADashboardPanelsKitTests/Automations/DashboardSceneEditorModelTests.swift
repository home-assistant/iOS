import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

// swiftformat:disable hoistAwait hoistTry

/// What the scene editor does with the server, without its views.
@MainActor
struct DashboardSceneEditorModelTests {
    private final class Server {
        var requests: [AutomationsServerRequest] = []
        /// What the server refuses, `nil` for nothing.
        var refuses: ((AutomationsServerRequest) -> Bool)?

        func answer(_ request: AutomationsServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
            requests.append(request)
            if refuses?(request) == true {
                return .failure(DashboardPanelError(message: "Refused"))
            }
            return DashboardAutomationsPreviewFixtures.answer(request)
        }
    }

    private let states: [String: HADashboardValue] = [
        "light.ceiling": ["state": "off", "brightness": .null],
        "light.floor_lamp": ["state": "on", "brightness": 200],
        "cover.blinds": ["state": "open", "current_position": 100],
    ]

    private func model(_ id: String?, server: Server) -> DashboardSceneEditorModel {
        let model = DashboardSceneEditorModel(sceneId: id) { server.answer($0) }
        model.currentState = { states[$0] }
        model.now = { Date(timeIntervalSince1970: 1_800_000_000) }
        return model
    }

    @Test func aStoredSceneOpensInReviewAndSavesWhatItHolds() async {
        let server = Server()
        let model = model("1700000000010", server: server)
        await model.load()
        #expect(model.phase == .loaded)
        #expect(model.mode == .review)
        #expect(!model.isDirty)
        #expect(model.config.value == DashboardEditorPreviewFixtures.movieNight)
        model.config.name = "Film"
        model.remove(entityIds: ["cover.blinds"])
        #expect(model.isDirty)
        #expect(await model.save())
        var expected = DashboardEditorPreviewFixtures.movieNight.objectValue ?? [:]
        expected["name"] = "Film"
        expected["metadata"] = nil
        expected["entities"] = [
            "light.ceiling": ["state": "on", "brightness": 80, "color_temp_kelvin": 2200], "light.floor_lamp": "off",
        ]
        #expect(server.requests.last == .save(kind: .scene, id: "1700000000010", config: .object(expected)))
        #expect(!model.isDirty)
    }

    @Test func liveEditAppliesTheSceneKeepsWhatIsThereNowAndPutsTheHomeBack() async {
        let server = Server()
        let model = model("1700000000010", server: server)
        await model.load()
        await model.enterLive(sceneEntityId: "scene.movie_night")
        #expect(model.mode == .live)
        #expect(server.requests.last == .activateScene(entityId: "scene.movie_night"))
        #expect(model.storedStates == states)
        #expect(await model.save())
        // Saved from Live Edit: the entities as they are, the mark of the one added on its own kept.
        #expect(server.requests.last == .save(kind: .scene, id: "1700000000010", config: [
            "id": "1700000000010", "name": "Movie night", "icon": "mdi:movie-open",
            "entities": .object(states),
            "metadata": ["cover.blinds": ["entity_only": true]],
        ]))
        await model.exitLive()
        #expect(model.mode == .review)
        #expect(server.requests.last == .applyScene(entities: .object(states)))
        #expect(model.storedStates.isEmpty)
    }

    @Test func aSceneTheServerDoesNotApplyIsNotEditedLive() async {
        let server = Server()
        let model = model("1700000000010", server: server)
        await model.load()
        server.refuses = { $0 == .activateScene(entityId: "scene.movie_night") }
        await model.enterLive(sceneEntityId: "scene.movie_night")
        #expect(model.mode == .review)
        #expect(model.error == "Refused")
        #expect(model.storedStates.isEmpty)
    }

    /// The home is still as the scene made it: what it was has to be there to try again.
    @Test func whatTheHomeWasIsKeptUntilItIsPutBack() async {
        let server = Server()
        let model = model("1700000000010", server: server)
        await model.load()
        await model.enterLive(sceneEntityId: "scene.movie_night")
        server.refuses = { _ in true }
        let isRestored = await model.exitLive()
        #expect(!isRestored)
        #expect(model.error == "Refused")
        #expect(model.storedStates == states)
        // It is not left without a word, and a scene refused now does not take the states away.
        #expect(model.isDirty)
        await model.enterLive(sceneEntityId: "scene.movie_night")
        #expect(model.mode == .review)
        #expect(model.storedStates == states)
        server.refuses = nil
        let isRestoredNow = await model.exitLive()
        #expect(isRestoredNow)
        #expect(model.storedStates.isEmpty)
    }

    @Test func aNewSceneIsMadeInLiveEditAndSavedUnderTheTime() async {
        let server = Server()
        let model = model(nil, server: server)
        await model.load()
        #expect(model.mode == .live)
        #expect(model.isDirty)
        model.config.name = "Evening"
        model.add(entityId: "light.floor_lamp", entityOnly: true)
        model.add(entityId: "light.gone", entityOnly: true)
        #expect(model.config.entities.keys.sorted() == ["light.floor_lamp"])
        #expect(await model.save())
        #expect(model.id == "1800000000000")
        #expect(server.requests == [.save(kind: .scene, id: "1800000000000", config: [
            "name": "Evening",
            "entities": ["light.floor_lamp": ["state": "on", "brightness": 200]],
            "metadata": ["light.floor_lamp": ["entity_only": true]],
        ])])
    }

    @Test func deletingAndFailingToLoad() async {
        let server = Server()
        let model = model("1700000000010", server: server)
        await model.load()
        #expect(await model.delete())
        #expect(server.requests.last == .delete(kind: .scene, id: "1700000000010"))
        let missing = self.model("missing", server: server)
        await missing.load()
        #expect(missing.phase == .failed("Resource not found"))
    }
}
