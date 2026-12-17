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

    init() {}

    init(serverId: String, language: String, category: String) {
        self.serverId = serverId
        self.language = language
        self.category = category
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        try await .result(value: AppIntentServerAPI.reply(
            to: .translations,
            on: server(),
            data: ["language": language, "category": category]
        ))
    }
}
