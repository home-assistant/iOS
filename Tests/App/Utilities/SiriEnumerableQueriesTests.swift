import AppIntents
import GRDB
import HAKit
import HAKit_Mocks
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

@Suite(.sharedState)
struct SiriEnumerableQueriesTests {
    private static let entityIds = [
        "light.kitchen",
        "cover.garage",
        "climate.hall",
        "lock.door",
        "script.night",
        "scene.movie",
        "automation.away",
        "todo.shopping",
    ]

    private func uniqueId(_ serverId: String, _ entityId: String) -> String {
        ServerEntity.uniqueId(serverId: serverId, entityId: entityId)
    }

    private func identifiers(_ collection: IntentItemCollection<some AppEntity>) -> [String] {
        collection.sections.flatMap(\.items).map { "\($0.value.id)" }
    }

    private func seed(serverId: String) async throws {
        try await Current.database().write { db in
            for entityId in Self.entityIds {
                try HAAppEntity(
                    id: ServerEntity.uniqueId(serverId: serverId, entityId: entityId),
                    entityId: entityId,
                    serverId: serverId,
                    domain: entityId.components(separatedBy: ".").first ?? "",
                    name: entityId,
                    icon: nil,
                    rawDeviceClass: nil,
                    entityCategory: nil,
                    isHidden: nil
                ).insert(db, onConflict: .replace)
            }
            try AppArea(
                id: "\(serverId)-area",
                serverId: serverId,
                areaId: "area",
                name: "Home",
                aliases: [],
                picture: nil,
                icon: nil,
                sortOrder: nil,
                entities: Set(Self.entityIds),
                floorId: nil,
                floorName: nil
            ).insert(db, onConflict: .replace)
            try AppPanel(
                serverId: serverId,
                title: "Energy",
                path: "energy",
                component: "energy",
                showInSidebar: true
            ).insert(db, onConflict: .replace)
        }
    }

    private func clear(serverIds: [String]) async throws {
        try await SiriTestSeeding.clear(serverIds: serverIds)
        try await Current.database().write { db in
            for serverId in serverIds {
                _ = try AppArea.filter(Column(DatabaseTables.AppArea.serverId.rawValue) == serverId).deleteAll(db)
                _ = try AppPanel.filter(Column(DatabaseTables.AppPanel.serverId.rawValue) == serverId).deleteAll(db)
            }
        }
    }

    private func withSeededServers(count: Int, _ body: ([String]) async throws -> Void) async throws {
        let previousServers = Current.servers
        let previousApis = Current.cachedApis
        let manager = FakeServerManager(initial: count)
        Current.servers = manager
        Current.cachedApis = manager.all.reduce(into: [Identifier<Server>: HomeAssistantAPI]()) { apis, server in
            let api = HomeAssistantAPI(server: server)
            api.connection = HAMockConnection()
            apis[server.identifier] = api
        }
        let serverIds = manager.all.map(\.identifier.rawValue)
        for serverId in serverIds {
            try await seed(serverId: serverId)
        }
        let outcome: Result<Void, Error>
        do {
            try await body(serverIds)
            outcome = .success(())
        } catch {
            outcome = .failure(error)
        }
        try await clear(serverIds: serverIds)
        Current.servers = previousServers
        Current.cachedApis = previousApis
        try outcome.get()
    }

    @Test func controlEntitiesAreListedByIdentifier() async throws {
        guard #available(iOS 17.0, *) else { return }
        try await withSeededServers(count: 1) { serverIds in
            let serverId = serverIds[0]
            let controllable = try await identifiers(ControllableEntityAppEntityQuery().allEntities())
            let openable = try await identifiers(OpenableEntityAppEntityQuery().allEntities())
            let lights = try await identifiers(DimmableLightAppEntityQuery().allEntities())
            let thermostats = try await identifiers(ThermostatAppEntityQuery().allEntities())
            let locks = try await identifiers(LockAppEntityQuery().allEntities())
            let readable = try await identifiers(ReadableEntityAppEntityQuery().allEntities())
            let scripts = try await identifiers(IntentScriptAppEntityQuery().allEntities())

            #expect(controllable.contains(uniqueId(serverId, "light.kitchen")))
            #expect(!controllable.contains(uniqueId(serverId, "climate.hall")))
            #expect(openable.contains(uniqueId(serverId, "cover.garage")))
            #expect(!openable.contains(uniqueId(serverId, "light.kitchen")))
            #expect(lights == [uniqueId(serverId, "light.kitchen")])
            #expect(thermostats == [uniqueId(serverId, "climate.hall")])
            #expect(locks == [uniqueId(serverId, "lock.door")])
            #expect(readable.contains(uniqueId(serverId, "cover.garage")))
            #expect(!readable.contains(uniqueId(serverId, "lock.door")))
            #expect(scripts == [uniqueId(serverId, "script.night")])
        }
    }

    @Test func toDoListsAreListedByIdentifier() async throws {
        guard #available(iOS 27.0, *) else { return }
        try await withSeededServers(count: 1) { serverIds in
            let lists = try await ReminderListSchemaEntityQuery().allEntities()

            #expect(lists.map(\.id) == [uniqueId(serverIds[0], "todo.shopping")])
        }
    }

    @Test func aServerHiddenFromSiriIsLeftOutOfWhatSiriLists() async throws {
        guard #available(iOS 17.0, *) else { return }
        try await withSeededServers(count: 2) { serverIds in
            SiriServerExposure.setExposed(false, serverId: serverIds[1])

            let scenes = try await identifiers(IntentSceneAppEntityQuery().allEntities())
            let pickerScenes = try await identifiers(IntentSceneAppEntityQuery().suggestedEntities())
            let automations = try await identifiers(IntentAutomationAppEntityQuery().allEntities())
            let pickerAutomations = try await identifiers(IntentAutomationAppEntityQuery().suggestedEntities())
            let pages = try await PageAppEntityQuery().allEntities().sections.flatMap(\.items).map(\.value.serverId)
            let pickerPages = try await PageAppEntityQuery().suggestedEntities().sections.flatMap(\.items)
            let servers = try await IntentServerAppEntity.IntentServerAppEntityQuery().allEntities()
            let pickerServers = try await IntentServerAppEntity.IntentServerAppEntityQuery().suggestedEntities()

            #expect(scenes == [uniqueId(serverIds[0], "scene.movie")])
            #expect(pickerScenes.count == 2)
            #expect(automations == [uniqueId(serverIds[0], "automation.away")])
            #expect(pickerAutomations.count == 2)
            #expect(pages == [serverIds[0]])
            #expect(pickerPages.count == 2)
            #expect(servers.map(\.id) == [serverIds[0]])
            #expect(pickerServers.count == 2)
        }
    }

    @Test func camerasAreListedWithoutAPickedServer() async throws {
        guard #available(iOS 17.0, *) else { return }
        try await withSeededServers(count: 1) { serverIds in
            let server = try #require(Current.servers.all.first)
            let entity: (String) -> [String: Any] = { name in
                ["s": "idle", "a": ["friendly_name": name], "c": "context", "lc": 0.0, "lu": 0.0]
            }
            let api = HomeAssistantAPI(server: server)
            api.connection = WidgetStubConnection(
                respond: { _ in .failure(widgetStubUnexpected) },
                subscriptions: { _ in
                    (.success(.empty), [.dictionary(["a": ["camera.front_door": entity("Front door")]])])
                },
                subscriptionQueue: .main
            )
            Current.setCachedApi(api, for: server.identifier)

            let listed = try await IntentCameraEntityQuery().allEntities().sections.flatMap(\.items)
            SiriServerExposure.setExposed(false, serverId: serverIds[0])
            let listedWhileHidden = try await IntentCameraEntityQuery().allEntities().sections.flatMap(\.items)

            #expect(listed.map(\.value.entityId) == ["camera.front_door"])
            #expect(listed.map(\.value.serverId) == [serverIds[0]])
            #expect(listedWhileHidden.isEmpty)
        }
    }

    @Test func assistAndCameraSnapshotsRefuseAServerHiddenFromSiri() async throws {
        guard #available(iOS 17.0, *) else { return }
        try await withSeededServers(count: 1) { serverIds in
            SiriServerExposure.setExposed(false, serverId: serverIds[0])
            let withoutPipeline = AssistPromptAppIntent()
            withoutPipeline.prompt = "How many lights are on?"
            let withPipeline = AssistPromptAppIntent()
            withPipeline.prompt = "How many lights are on?"
            withPipeline.pipeline = AssistPipelineEntity.preferred(serverId: serverIds[0])
            let snapshot = GetCameraSnapshotAppIntent()
            snapshot.server = IntentServerAppEntity(identifier: .init(rawValue: serverIds[0]))
            snapshot.camera = IntentCameraEntity(
                serverId: serverIds[0],
                entityId: "camera.front_door",
                displayName: "Door"
            )

            await #expect(throws: ShortcutAppIntentError.self) {
                _ = try await withoutPipeline.perform()
            }
            await #expect(throws: ShortcutAppIntentError.self) {
                _ = try await withPipeline.perform()
            }
            await #expect(throws: ShortcutAppIntentError.self) {
                _ = try await snapshot.perform()
            }
        }
    }
}
