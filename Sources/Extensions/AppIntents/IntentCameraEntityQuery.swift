import AppIntents
import HAKit
import Shared

@available(iOS 17.0, macOS 14.0, watchOS 10.0, *)
struct IntentCameraEntityQuery: EntityQuery, EntityStringQuery {
    @IntentParameterDependency<GetCameraSnapshotAppIntent>(\.$server)
    var intent

    func entities(for identifiers: [String]) async throws -> [IntentCameraEntity] {
        try await Self.entities(for: identifiers, server: intent?.server.shortcutServer())
    }

    /// Takes the server rather than reading the intent's, which only the system can fill in, so the
    /// lookup can be tested.
    static func entities(for identifiers: [String], server: Server?) async throws -> [IntentCameraEntity] {
        let cameras = try await cameraEntities(server: server).flatMap(\.1)
        let matchedCameras = cameras.filter { identifiers.contains($0.id) }
        let matchedIdentifiers = Set(matchedCameras.map(\.id))
        let fallbackCameras = identifiers
            .filter { matchedIdentifiers.contains($0) == false }
            .compactMap(IntentCameraEntity.init(identifier:))
        return matchedCameras + fallbackCameras
    }

    func entities(matching string: String) async throws -> IntentItemCollection<IntentCameraEntity> {
        try await Self.cameraCollection(server: intent?.server.shortcutServer(), matching: string)
    }

    func suggestedEntities() async throws -> IntentItemCollection<IntentCameraEntity> {
        try await Self.cameraCollection(server: intent?.server.shortcutServer())
    }

    static func cameraCollection(server: Server?, matching string: String? = nil) async throws
        -> IntentItemCollection<IntentCameraEntity> {
        let sections = try await cameraEntities(server: server).map { server, cameras in
            let filteredCameras: [IntentCameraEntity]
            if let string, string.isEmpty == false {
                filteredCameras = cameras.filter {
                    $0.displayName.localizedCaseInsensitiveContains(string)
                        || $0.entityId.localizedCaseInsensitiveContains(string)
                }
            } else {
                filteredCameras = cameras
            }
            return IntentItemSection<IntentCameraEntity>(
                .init(stringLiteral: server.info.name),
                items: filteredCameras
            )
        }
        return .init(sections: sections)
    }

    private static func cameraEntities(server: Server?) async throws -> [(Server, [IntentCameraEntity])] {
        guard let server else {
            return []
        }

        let cameras = try await AppIntentServerAPI.entities(server: server, domain: .camera)
        return [(
            server,
            cameras.map { entity in
                IntentCameraEntity(
                    serverId: server.identifier.rawValue,
                    entityId: entity.entityId,
                    displayName: entity.attributes.friendlyName ?? entity.entityId
                )
            }
        )]
    }
}

@available(iOS 17.0, macOS 14.0, watchOS 10.0, *)
extension IntentCameraEntityQuery: EnumerableEntityQuery {
    // periphery:ignore - App Intents reads it when the app is built, no code does
    static let findIntentDescription: IntentDescription? = IntentDescription(.init(
        "app_intents.find.camera.description",
        defaultValue: "Finds your cameras by name or entity ID"
    ))

    func allEntities() async throws -> IntentItemCollection<IntentCameraEntity> {
        var sections: [IntentItemSection<IntentCameraEntity>] = []
        for server in Current.servers.all where SiriServerExposure.isExposed(serverId: server.identifier.rawValue) {
            if let collection = try? await Self.cameraCollection(server: server) {
                sections += collection.sections
            }
        }
        return .init(sections: sections)
    }
}
