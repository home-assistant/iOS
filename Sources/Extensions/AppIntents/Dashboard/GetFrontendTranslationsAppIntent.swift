import AppIntents
import Foundation
import Shared

/// Reads what a server's integrations call things in one language (the names of their entities'
/// states and attributes), as JSON.
struct GetFrontendTranslationsAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Get frontend translations"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    /// The language to read them in, as the frontend names it: `en`, `pt-BR`.
    @Parameter(title: "Language")
    var language: String

    /// The kind of translations to read, such as `entity` or `entity_component`.
    @Parameter(title: "Category")
    var category: String

    /// The integrations to read them for; all of them when empty.
    @Parameter(title: "Integrations")
    var integrations: [String]?

    init() {}

    init(serverId: String, language: String, category: String, integrations: [String]? = nil) {
        self.serverId = serverId
        self.language = language
        self.category = category
        self.integrations = integrations
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        // Only the categories the dashboards and settings read.
        guard DashboardTranslationCategory(rawValue: category) != nil else {
            throw ShortcutAppIntentError(L10n.AppIntents.Error.invalidResponse)
        }
        return try await .result(value: AppIntentServerAPI.reply(
            to: .translations,
            on: server(),
            data: integrations.flatMap { $0.isEmpty ? nil : $0 }.map {
                ["language": language, "category": category, "integration": $0]
            } ?? ["language": language, "category": category]
        ))
    }
}
