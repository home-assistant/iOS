import AppIntents
import Foundation
import PromiseKit
import Shared
import SwiftUI

final class SceneAppIntent: AppIntent, @unchecked Sendable {
    static let title: LocalizedStringResource = .init("widgets.scene.activate.title", defaultValue: "Activate scene")

    // periphery:ignore - App Intents reads it when the app is built, no code does
    static let description = IntentDescription(.init(
        "app_intents.scenes.description",
        defaultValue: "Activates a Home Assistant scene, which sets several devices to a saved state at once"
    ))

    @Parameter(
        title: LocalizedStringResource("app_intents.scenes.parameter.scene.title", defaultValue: "Scene"),
        description: LocalizedStringResource(
            "app_intents.scenes.parameter.scene.description",
            defaultValue: "The scene to activate, by the name it has in Home Assistant"
        )
    )
    var scene: IntentSceneEntity

    @Parameter(
        title: LocalizedStringResource(
            "app_intents.notify_when_run.title",
            defaultValue: "Notify when run"
        ),
        description: LocalizedStringResource(
            "app_intents.notify_when_run.description",
            defaultValue: "Shows notification after executed"
        ),
        default: true
    )
    var showConfirmationNotification: Bool

    @Parameter(
        title: LocalizedStringResource(
            "app_intents.haptic_confirmation.title",
            defaultValue: "Haptic confirmation"
        ),
        description: LocalizedStringResource(
            "app_intents.haptic_confirmation.description",
            defaultValue: "Whether the device plays a haptic tap once it has run"
        ),
        default: false
    )
    var hapticConfirmation: Bool

    func perform() async throws -> some IntentResult & ReturnsValue<Bool> & ProvidesDialog {
        await Current.connectivity.refreshNetworkInformation()
        if hapticConfirmation {
            AppIntentHaptics.notify()
        }

        let success: Bool = try await withCheckedThrowingContinuation { continuation in
            guard let server = Current.servers.all.first(where: { $0.identifier.rawValue == scene.serverId }),
                  let api = Current.api(for: server) else {
                continuation.resume(returning: false)
                return
            }
            api.CallService(
                domain: Domain.scene.rawValue,
                service: Service.turnOn.rawValue,
                serviceData: ["entity_id": scene.entityId],
                triggerSource: .AppIntent
            )
            .pipe { [weak self] result in
                switch result {
                case .fulfilled:
                    continuation.resume(returning: true)
                case let .rejected(error):
                    Current.Log
                        .error(
                            "Failed to execute scene from SceneAppIntent, name: \(String(describing: self?.scene.displayString)), error: \(error.localizedDescription)"
                        )
                    continuation.resume(returning: false)
                }
            }
        }
        if showConfirmationNotification {
            Current.notificationDispatcher.send(.init(
                id: .sceneAppIntentRun,
                title: success ? L10n.AppIntents.Scenes.SuccessMessage.content(scene.displayString) : L10n.AppIntents
                    .Scenes.FailureMessage.content(scene.displayString)
            ))
        }

        DataWidgetsUpdater.update()

        let dialog = success
            ? L10n.AppIntents.Scenes.SuccessMessage.content(scene.displayString)
            : L10n.AppIntents.Scenes.FailureMessage.content(scene.displayString)
        return .result(value: success, dialog: .init(stringLiteral: dialog))
    }
}

#if canImport(AppIntents, _version: 301.2.12) && !os(watchOS)
@available(iOS 27.3, macOS 27.3, *)
extension SceneAppIntent: ToolIntent {}
#endif
