import AppIntents
import Foundation
import HAKit
import Shared
import SwiftUI
import WidgetKit

struct CustomWidgetToggleAppIntent: AppIntent {
    static var title: LocalizedStringResource = "Toggle"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    @Parameter(title: "Server")
    var serverId: String?
    @Parameter(title: "Domain")
    var domain: String?
    @Parameter(title: "Entity ID")
    var entityId: String?
    @Parameter(title: "Is widget showing states?")
    var widgetShowingStates: Bool?
    @Parameter(title: "Target state")
    var targetValue: Bool?

    func perform() async throws -> some IntentResult {
        Current.Log.verbose(
            "ToggleAppIntent: perform started, serverId: \(String(describing: serverId)), domain: \(String(describing: domain)), entityId: \(String(describing: entityId)), widgetShowingStates: \(String(describing: widgetShowingStates))"
        )
        guard let serverId,
              let domainString = domain,
              let entityId,
              let widgetShowingStates else {
            Current.Log
                .error(
                    "ToggleAppIntent: missing parameters, serverId: \(String(describing: serverId)), domain: \(String(describing: domain)), entityId: \(String(describing: entityId)), widgetShowingStates: \(String(describing: widgetShowingStates))"
                )
            return .result()
        }
        guard let domain = Domain(rawValue: domainString) else {
            Current.Log.error("ToggleAppIntent: unknown domain '\(domainString)', entityId: \(entityId)")
            return .result()
        }
        guard let connection = CustomWidgetIntentHelper.resolveConnection(
            serverId: serverId,
            intentName: "ToggleAppIntent"
        ) else {
            return .result()
        }
        guard domain.canToggle else {
            Current.Log.error(
                "ToggleAppIntent: \(domain.rawValue) cannot be toggled, entityId: \(entityId), serverId: \(serverId)"
            )
            return .result()
        }
        Current.Log.verbose(
            "ToggleAppIntent: toggling, serverId: \(serverId), domain: \(domain.rawValue), entityId: \(entityId)"
        )
        AppIntentHaptics.notify()
        // What the entity's state reads once the call has taken effect; `nil` when that can't be told.
        var hasSettled: ((String) -> Bool)?
        do {
            if let targetValue {
                guard WidgetOptimisticToggle.supports(domain) else {
                    throw EntityToggler.ToggleError.domainNotToggleable(domain)
                }
                // A repeated tap on the same timeline must not undo the first request.
                try await connection.send(.callService(
                    domain: .init(stringLiteral: domain.rawValue),
                    service: .init(stringLiteral: targetValue ? Service.turnOn.rawValue : Service.turnOff.rawValue),
                    data: ["entity_id": entityId]
                )).promise.asyncValue(timeout: 10)
                let target: Domain.State = targetValue ? .on : .off
                hasSettled = { $0 == target.rawValue }
            } else if let previousState = try await EntityToggler.toggle(
                domain: domain,
                entityId: entityId,
                connection: connection
            ) {
                hasSettled = { $0 != previousState }
            }
            Current.Log.verbose(
                "ToggleAppIntent: toggled, serverId: \(serverId), domain: \(domain.rawValue), entityId: \(entityId)"
            )
        } catch {
            Current.Log
                .error(
                    "Failed to execute ToggleAppIntent, serverId: \(serverId), domain: \(domain), entityId: \(entityId), error: \(error)"
                )
            Current.notificationDispatcher.send(.init(
                id: .intentToggleFailed,
                title: L10n.Widgets.Custom.IntentToggleFailed.title,
                body: L10n.Widgets.Custom.IntentToggleFailed.body
            ))
        }
        _ = try await ResetAllCustomWidgetConfirmationAppIntent().perform()
        if widgetShowingStates, let hasSettled {
            await Self.waitForState(of: entityId, connection: connection, until: hasSettled)
        }
        WidgetEntitiesStateCache.invalidateAll()
        return .result()
    }

    /// Holds the widget until the entity reports the state the tap asked for, so the reload that
    /// follows shows it: not every integration has updated the state by the time the call returns.
    ///
    /// iOS ignores every tap on a widget while one of its intents runs, so this used to be a flat
    /// second that left the other tiles dead after each tap. The state is read straight away
    /// instead — usually it has already moved — and polled only while it hasn't, up to that second.
    /// A state that can't be read is not asked for again: the rest of the second is waited out.
    static func waitForState(
        of entityId: String,
        connection: HAConnection,
        timeout: TimeInterval = 1,
        pollInterval: TimeInterval = 0.2,
        until hasSettled: @escaping (String) -> Bool
    ) async {
        let deadline = Date().addingTimeInterval(timeout)
        while true {
            let remaining = deadline.timeIntervalSinceNow
            guard remaining > 0 else { break }
            let answer = try? await connection.send(.init(type: .rest(.get, "states/\(entityId)")), timeout: remaining)
            if let state = answer?.decode("state", fallback: String?.none), hasSettled(state) {
                return
            }
            let untilDeadline = deadline.timeIntervalSinceNow
            let pause = answer == nil ? untilDeadline : min(pollInterval, untilDeadline)
            guard pause > 0 else { break }
            try? await Task.sleep(nanoseconds: UInt64(pause * 1_000_000_000))
        }
        Current.Log.verbose("ToggleAppIntent: \(entityId) didn't report its new state within \(timeout) s")
    }
}
