import AppIntents
import Foundation
import HAKit
import HAKit_PromiseKit
import Shared
import SwiftUI

/// Runs a domain's main action outright: presses a button, activates a scene, runs a script,
/// triggers an automation.
struct CustomWidgetActivateAppIntent: AppIntent {
    static var title: LocalizedStringResource = "Activate"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    @Parameter(title: "Server")
    var serverId: String?
    @Parameter(title: "Domain")
    var domain: String?
    @Parameter(title: "Entity ID")
    var entityId: String?
    /// The custom widget and tile that ran this, so the tile can confirm it ran.
    @Parameter(title: "Widget Id")
    var widgetId: String?
    @Parameter(title: "Item Id")
    var itemId: String?

    func perform() async throws -> some IntentResult {
        Current.Log.verbose(
            "ActivateAppIntent: perform started, serverId: \(String(describing: serverId)), domain: \(String(describing: domain)), entityId: \(String(describing: entityId))"
        )
        guard let serverId, let domainString = domain, let entityId else {
            Current.Log
                .error(
                    "ActivateAppIntent: missing parameters, serverId: \(String(describing: serverId)), domain: \(String(describing: domain)), entityId: \(String(describing: entityId))"
                )
            return .result()
        }
        guard let domain = Domain(rawValue: domainString) else {
            Current.Log.error("ActivateAppIntent: unknown domain '\(domainString)', entityId: \(entityId)")
            return .result()
        }
        guard let connection = CustomWidgetIntentHelper.resolveConnection(
            serverId: serverId,
            intentName: "ActivateAppIntent"
        ) else {
            return .result()
        }
        AppIntentHaptics.notify()

        guard let request = HATypedRequest<HAResponseVoid>.mainAction(domain: domain, entityId: entityId) else {
            Current.Log
                .error(
                    "ActivateAppIntent: unsupported domain \(domain), entityId: \(entityId), serverId: \(serverId)"
                )
            return .result()
        }

        Current.Log.verbose(
            "ActivateAppIntent: sending activate action, serverId: \(serverId), domain: \(domain.rawValue), entityId: \(entityId)"
        )
        let succeeded: Bool = await withCheckedContinuation { continuation in
            connection.send(request).promise.pipe { result in
                switch result {
                case .fulfilled:
                    Current.Log.verbose(
                        "ActivateAppIntent: activate action succeeded, serverId: \(serverId), domain: \(domain.rawValue), entityId: \(entityId)"
                    )
                    continuation.resume(returning: true)
                case let .rejected(error):
                    Current.Log
                        .error(
                            "Failed to execute ActivateAppIntent, serverId: \(serverId), domain: \(domain), entityId: \(entityId), error: \(error)"
                        )
                    Current.notificationDispatcher.send(.init(
                        id: .intentActivateFailed,
                        title: L10n.Widgets.Custom.IntentActivateFailed.title,
                        body: L10n.Widgets.Custom.IntentActivateFailed.body
                    ))

                    continuation.resume(returning: false)
                }
            }
        }
        _ = try await ResetAllCustomWidgetConfirmationAppIntent().perform()
        if succeeded {
            CustomWidgetItemCompletion.record(widgetId: widgetId, itemId: itemId)
        }
        return .result()
    }
}
