import AppIntents
import Shared

struct UpdateSensorsAppIntent: AppIntent, CustomIntentMigratedAppIntent {
    // Carries over shortcuts built with the deprecated SiriKit UpdateSensorsIntent
    static let intentClassName = "UpdateSensorsIntent"

    static var title: LocalizedStringResource = .init(
        "app_intents.update_sensors.title",
        defaultValue: "Update sensors"
    )

    static var description = IntentDescription(.init(
        "app_intents.update_sensors.description",
        defaultValue: "Send a sensor update to Home Assistant"
    ))

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        await Current.connectivity.refreshNetworkInformation()
        let failedServers = try await Current.apis.asyncCompactMap { api -> String? in
            do {
                try await api.UpdateSensors(trigger: .AppShortcut).async(timeout: 10)
                return nil
            } catch {
                return "\(api.server.info.name): \(error.localizedDescription)"
            }
        }

        guard failedServers.isEmpty == false else {
            return .result(value: L10n.AppIntents.UpdateSensors.success)
        }

        return .result(value: L10n.AppIntents.Error.failedServers(failedServers.joined(separator: ", ")))
    }
}

#if canImport(AppIntents, _version: 301.2.12) && !os(watchOS)
@available(iOS 27.3, macOS 27.3, *)
extension UpdateSensorsAppIntent: ToolIntent {}
#endif
