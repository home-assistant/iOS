import AppIntents
import Foundation
import PromiseKit
import Shared
import SwiftUI

final class AutomationAppIntent: AppIntent, @unchecked Sendable {
    static let title: LocalizedStringResource = .init(
        "widgets.automation.trigger.title",
        defaultValue: "Trigger automation"
    )

    // periphery:ignore - App Intents reads it when the app is built, no code does
    static let description = IntentDescription(.init(
        "app_intents.automations.description",
        defaultValue: "Runs the actions of a Home Assistant automation now"
    ))

    @Parameter(
        title: LocalizedStringResource(
            "app_intents.automations.parameter.automation.title",
            defaultValue: "Automation"
        ),
        description: LocalizedStringResource(
            "app_intents.automations.parameter.automation.description",
            defaultValue: "The automation to trigger, by the name it has in Home Assistant"
        )
    )
    var automation: IntentAutomationEntity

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
            guard let server = Current.servers.all.first(where: { $0.identifier.rawValue == automation.serverId }),
                  let api = Current.api(for: server) else {
                continuation.resume(returning: false)
                return
            }
            api.CallService(
                domain: Domain.automation.rawValue,
                service: Service.trigger.rawValue,
                serviceData: ["entity_id": automation.entityId],
                triggerSource: .AppIntent
            )
            .pipe { [weak self] result in
                switch result {
                case .fulfilled:
                    continuation.resume(returning: true)
                case let .rejected(error):
                    Current.Log
                        .error(
                            "Failed to execute automation from AutomationAppIntent, name: \(String(describing: self?.automation.displayString)), error: \(error.localizedDescription)"
                        )
                    continuation.resume(returning: false)
                }
            }
        }
        if showConfirmationNotification {
            Current.notificationDispatcher.send(.init(
                id: .automationAppIntentRun,
                title: success ? L10n.AppIntents.Automations.SuccessMessage.content(automation.displayString) : L10n
                    .AppIntents
                    .Automations.FailureMessage.content(automation.displayString)
            ))
        }

        DataWidgetsUpdater.update()

        let dialog = success
            ? L10n.AppIntents.Automations.SuccessMessage.content(automation.displayString)
            : L10n.AppIntents.Automations.FailureMessage.content(automation.displayString)
        return .result(value: success, dialog: .init(stringLiteral: dialog))
    }
}

#if canImport(AppIntents, _version: 301.2.12) && !os(watchOS)
@available(iOS 27.3, macOS 27.3, *)
extension AutomationAppIntent: ToolIntent {}
#endif
