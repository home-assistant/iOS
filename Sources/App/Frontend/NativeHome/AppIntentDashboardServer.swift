import AppIntents
import Foundation
import Shared

/// Puts the dashboards' questions to a server through the app's hidden App Intents, one for each,
/// and reads their JSON replies. Which questions to ask, and when, is ``DashboardLoader``'s.
struct AppIntentDashboardServer: DashboardServerAsking {
    /// The identifier of the server to ask.
    let serverId: String

    func answer(to question: DashboardServerQuestion) async -> HADashboardValue? {
        do {
            return try await HADashboardValue(jsonText: reply(to: question))
        } catch {
            Current.Log.info("Native home: a question to the server failed: \(error)")
            return nil
        }
    }

    private func reply(to question: DashboardServerQuestion) async throws -> String? {
        switch question {
        case .config:
            try await GetServerConfigurationAppIntent(serverId: serverId).perform().value
        case .currentUser:
            try await GetCurrentUserAppIntent(serverId: serverId).perform().value
        case .areas:
            try await GetAreaRegistryAppIntent(serverId: serverId).perform().value
        case .floors:
            try await GetFloorRegistryAppIntent(serverId: serverId).perform().value
        case .devices:
            try await GetDeviceRegistryAppIntent(serverId: serverId).perform().value
        case .entities:
            try await GetEntityRegistryAppIntent(serverId: serverId).perform().value
        case .panels:
            try await GetPanelsAppIntent(serverId: serverId).perform().value
        case .entityIcons:
            try await GetEntityIconsAppIntent(serverId: serverId).perform().value
        case .energyPreferences:
            try await GetEnergyPreferencesAppIntent(serverId: serverId).perform().value
        case .themes:
            try await GetThemesAppIntent(serverId: serverId).perform().value
        case .commonControls:
            try await GetCommonControlsAppIntent(serverId: serverId).perform().value
        case .entityOrder:
            try await GetEntityOrderAppIntent(serverId: serverId).perform().value
        case let .frontendUserData(key):
            try await GetFrontendUserDataAppIntent(serverId: serverId, key: key.rawValue).perform().value
        case let .frontendSystemData(key):
            try await GetFrontendSystemDataAppIntent(serverId: serverId, key: key.rawValue).perform().value
        case let .translations(language, category):
            try await GetFrontendTranslationsAppIntent(
                serverId: serverId,
                language: language,
                category: category.rawValue
            ).perform().value
        case let .integrationTranslations(language, category, integrations):
            try await GetFrontendTranslationsAppIntent(
                serverId: serverId,
                language: language,
                category: category.rawValue,
                integrations: integrations
            ).perform().value
        case let .dashboardConfiguration(urlPath):
            try await GetDashboardConfigurationAppIntent(serverId: serverId, urlPath: urlPath).perform().value
        case .repairs:
            try await GetRepairsAppIntent(serverId: serverId).perform().value
        }
    }
}
