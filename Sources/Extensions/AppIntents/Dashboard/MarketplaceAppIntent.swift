import AppIntents
import Foundation
import Shared

/// Reads what the Marketplace's pages show, or asks the server to do what they offer: to install, update
/// or uninstall a repository, to add one from a link. Hands back the server's reply as JSON.
///
/// Installing runs code nobody at Home Assistant reviewed: the pages say so and ask first, the server
/// refuses it until its warning is accepted, and the app sends nothing of theirs for anybody but an
/// administrator.
struct MarketplaceAppIntent: AppIntent, DashboardServerAppIntent {
    static var title: LocalizedStringResource = "Marketplace"
    static var isDiscoverable: Bool = false

    // No translation needed below, this is not a discoverable intent
    /// The identifier of the server to ask.
    @Parameter(title: "Server")
    var serverId: String

    /// The command to send: one of the Marketplace's, by its WebSocket name.
    @Parameter(title: "Command")
    var command: String

    /// The command's fields, as JSON.
    @Parameter(title: "Data")
    var dataJSON: String

    init() {}

    init(serverId: String, command: DashboardServerCommand, dataJSON: String) {
        self.serverId = serverId
        self.command = command.rawValue
        self.dataJSON = dataJSON
    }

    /// Only the Marketplace's commands are sent from here, each with the fields it can have.
    static let fields: [DashboardServerCommand: Set<String>] = [
        .marketplaceInfo: [],
        .marketplaceAcceptWarning: [],
        .marketplaceConnectGitHub: [],
        .marketplaceRepositories: [],
        .marketplaceDetectRepository: ["repository"],
        .marketplaceAddRepository: ["repository", "category"],
        .marketplaceRemoveRepository: ["repository"],
        .marketplaceDismissNew: ["repository", "categories"],
        .marketplaceRepository: ["repository_id"],
        .marketplaceReleases: ["repository_id"],
        .marketplaceInstall: ["repository", "version", "confirm_replace_built_in"],
        .marketplaceUninstall: ["repository"],
        .marketplacePreReleases: ["repository", "show_beta"],
        .marketplaceRefresh: ["repository"],
    ]

    /// How long the app waits for a command that reads from GitHub or writes files: the server answers once
    /// it is done.
    static let longTimeout: TimeInterval = 600

    /// How long a command's reply is waited for; `nil` for as long as any other.
    static func timeout(of command: DashboardServerCommand) -> TimeInterval? {
        switch command {
        case .marketplaceDetectRepository, .marketplaceAddRepository, .marketplaceRepository, .marketplaceReleases,
             .marketplaceInstall, .marketplaceUninstall, .marketplacePreReleases, .marketplaceRefresh:
            longTimeout
        default:
            nil
        }
    }

    /// Whether a command may be sent with these fields from here.
    static func allows(_ command: DashboardServerCommand, fields: [String: Any]) -> Bool {
        Self.fields[command].map { Set(fields.keys).isSubset(of: $0) } ?? false
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> {
        guard let command = DashboardServerCommand(rawValue: command),
              let data = dataJSON.data(using: .utf8),
              let fields = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              Self.allows(command, fields: fields) else {
            throw ShortcutAppIntentError(L10n.AppIntents.Error.invalidResponse)
        }
        return try await .result(value: AppIntentServerAPI.reply(
            to: command,
            on: server(),
            data: fields,
            timeout: Self.timeout(of: command)
        ))
    }
}
