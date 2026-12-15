import AppIntents
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

@Suite(.sharedState)
struct SiriEnumerableQueriesTests {
    @Test func controlEntitiesAreListedInFull() async throws {
        guard #available(iOS 17.0, *) else { return }
        let controllable = try await ControllableEntityAppEntityQuery().allEntities()
        let offeredControllable = try await ControllableEntityAppEntityQuery().suggestedEntities()
        let openable = try await OpenableEntityAppEntityQuery().allEntities()
        let offeredOpenable = try await OpenableEntityAppEntityQuery().suggestedEntities()
        let lights = try await DimmableLightAppEntityQuery().allEntities()
        let offeredLights = try await DimmableLightAppEntityQuery().suggestedEntities()
        let thermostats = try await ThermostatAppEntityQuery().allEntities()
        let offeredThermostats = try await ThermostatAppEntityQuery().suggestedEntities()
        let locks = try await LockAppEntityQuery().allEntities()
        let offeredLocks = try await LockAppEntityQuery().suggestedEntities()
        let readable = try await ReadableEntityAppEntityQuery().allEntities()
        let offeredReadable = try await ReadableEntityAppEntityQuery().suggestedEntities()

        #expect(identifiers(controllable) == identifiers(offeredControllable))
        #expect(identifiers(openable) == identifiers(offeredOpenable))
        #expect(identifiers(lights) == identifiers(offeredLights))
        #expect(identifiers(thermostats) == identifiers(offeredThermostats))
        #expect(identifiers(locks) == identifiers(offeredLocks))
        #expect(identifiers(readable) == identifiers(offeredReadable))
    }

    @Test func scenesScriptsAndAutomationsAreListedInFull() async throws {
        guard #available(iOS 17.0, *) else { return }
        let scenes = try await IntentSceneAppEntityQuery().allEntities()
        let offeredScenes = try await IntentSceneAppEntityQuery().suggestedEntities()
        let scripts = try await IntentScriptAppEntityQuery().allEntities()
        let offeredScripts = try await IntentScriptAppEntityQuery().suggestedEntities()
        let automations = try await IntentAutomationAppEntityQuery().allEntities()
        let offeredAutomations = try await IntentAutomationAppEntityQuery().suggestedEntities()

        #expect(identifiers(scenes) == identifiers(offeredScenes))
        #expect(identifiers(scripts) == identifiers(offeredScripts))
        #expect(identifiers(automations) == identifiers(offeredAutomations))
    }

    @Test func camerasPagesAndServersAreListedInFull() async throws {
        guard #available(iOS 18.0, *) else { return }
        let cameras = try await IntentCameraEntityQuery().allEntities()
        let offeredCameras = try await IntentCameraEntityQuery().suggestedEntities()
        let pages = try await PageAppEntityQuery().allEntities()
        let offeredPages = try await PageAppEntityQuery().suggestedEntities()
        let servers = try await IntentServerAppEntity.IntentServerAppEntityQuery().allEntities()
        let offeredServers = try await IntentServerAppEntity.IntentServerAppEntityQuery().suggestedEntities()

        #expect(identifiers(cameras) == identifiers(offeredCameras))
        #expect(identifiers(pages) == identifiers(offeredPages))
        #expect(servers.map(\.id) == offeredServers.map(\.id))
    }

    @Test func toDoListsAreListedInFull() async throws {
        guard #available(iOS 27.0, *) else { return }
        let lists = try await ReminderListSchemaEntityQuery().allEntities()
        let offeredLists = try await ReminderListSchemaEntityQuery().suggestedEntities()

        #expect(lists.map(\.id) == offeredLists.map(\.id))
    }

    private func identifiers(_ collection: IntentItemCollection<some AppEntity>) -> [String] {
        collection.sections.flatMap(\.items).map { "\($0.value.id)" }
    }
}
