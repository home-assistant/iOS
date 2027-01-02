import AppIntents
import Shared
#if os(macOS)
import AppKit
#else
import UIKit
#endif
import UniformTypeIdentifiers

@available(iOS 17.0, macOS 14.0, watchOS 10.0, *)
struct GetCameraSnapshotAppIntent: AppIntent, CustomIntentMigratedAppIntent {
    // Carries over shortcuts built with the deprecated SiriKit GetCameraImageIntent
    static let intentClassName = "GetCameraImageIntent"

    static var title: LocalizedStringResource = .init(
        "app_intents.get_camera_snapshot.title",
        defaultValue: "Get camera snapshot"
    )

    static var description = IntentDescription(.init(
        "app_intents.get_camera_snapshot.description",
        defaultValue: "Get a single still frame from a camera"
    ))

    static var parameterSummary: some ParameterSummary {
        Summary {
            \.$server
            \.$camera
        }
    }

    @Parameter(
        title: .init("app_intents.server.title", defaultValue: "Server"),
        description: .init(
            "app_intents.get_camera_snapshot.server.description",
            defaultValue: "The Home Assistant server the camera belongs to"
        )
    )
    var server: IntentServerAppEntity

    @Parameter(
        title: .init("app_intents.get_camera_snapshot.camera.title", defaultValue: "Camera"),
        description: .init(
            "app_intents.get_camera_snapshot.camera.description",
            defaultValue: "The camera to take the picture from"
        )
    )
    var camera: IntentCameraEntity

    func perform() async throws -> some IntentResult & ReturnsValue<IntentFile> {
        await Current.connectivity.refreshNetworkInformation()
        guard let server = server.shortcutServer(),
              SiriServerExposure.isExposed(serverId: server.identifier.rawValue),
              IntentServerAppEntity.shortcutServer(for: camera.serverId)?.identifier == server.identifier,
              let api = Current.api(for: server) else {
            throw ShortcutAppIntentError(L10n.AppIntents.Error.noServer)
        }

        let image = try await api.getCameraSnapshot(cameraEntityID: camera.entityId).async()
        guard let pngData = image.pngData() else {
            throw ShortcutAppIntentError(L10n.AppIntents.GetCameraSnapshot.Error.pngConversion)
        }

        let filename = "\(camera.entityId)_snapshot.png"
        return .result(value: .init(data: pngData, filename: filename, type: .png))
    }
}

#if canImport(AppIntents, _version: 301.2.12) && !os(watchOS)
@available(iOS 27.3, macOS 27.3, *)
extension GetCameraSnapshotAppIntent: ToolIntent {}
#endif
