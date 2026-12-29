import Foundation

/// The REST endpoints the system's pages and the developer tools reach, as the frontend reaches
/// them: Home Assistant Core's log file, a log the Supervisor keeps (of a provider, or of an app,
/// of this startup or an earlier one), an entity's state as the developer tools set it, the events
/// something listens to, a backup handed to the server, and an integration's entry deleted.
///
/// These are the only paths ``SystemPagesRESTAppIntent`` sends anything to.
public enum SystemPagesEndpoint: String, CaseIterable, Sendable {
    /// `GET /api/error_log`, which answers text.
    case errorLog = "error_log"
    /// `GET /api/hassio/<provider>/logs[/boots/<boot>]?lines=<count>`, the provider being an app's
    /// `addons/<slug>` too. It answers text.
    case supervisorLog = "supervisor_log"
    /// `POST /api/states/<entity id>`, with the state and its attributes as JSON.
    case setState = "set_state"
    /// `GET /api/events`: the event types something listens to.
    case eventListeners = "event_listeners"
    /// `POST /api/backup/upload?agent_id=<agent>[&agent_id=<agent>…]`, with the backup as the file of
    /// a form.
    case uploadBackup = "upload_backup"
    /// `DELETE /api/config/config_entries/entry/<entry id>`
    case deleteConfigEntry = "delete_config_entry"

    /// What every path starts with.
    static let root = "/api/"
    /// The log file's path, under the root.
    static let errorLogPath = ["error_log"]
    /// What the Supervisor's paths start with, and the parts a log's path is made of.
    static let supervisorComponent = "hassio"
    static let appsComponent = "addons"
    static let logsComponent = "logs"
    static let bootsComponent = "boots"
    /// The one query a log takes: how many of its last lines.
    static let linesQuery = "lines"
    /// What an entity's state is set under.
    static let statesComponent = "states"
    static let eventsPath = ["events"]
    /// Where a backup is uploaded, and the query that names each location it is stored in.
    static let uploadPath = ["backup", "upload"]
    static let agentQuery = "agent_id"
    /// What a backup is uploaded as.
    public static let backupContentType = "application/x-tar"
    /// What an integration's entry is deleted under.
    static let configEntryPath = ["config", "config_entries", "entry"]
    /// What the body of a state holds, and nothing else.
    public static let stateFields: Set<String> = ["state", "attributes"]

    /// The method the endpoint takes.
    public var method: String {
        switch self {
        case .errorLog, .supervisorLog, .eventListeners: "GET"
        case .setState, .uploadBackup: "POST"
        case .deleteConfigEntry: "DELETE"
        }
    }

    /// Whether the endpoint answers text rather than JSON.
    public var answersText: Bool {
        self == .errorLog || self == .supervisorLog
    }

    /// Whether the endpoint is sent a file, as a form.
    public var takesFile: Bool {
        self == .uploadBackup
    }

    /// A request the pages may send: which endpoint it is, the path's components under `/api/`
    /// and its query, or `nil` when the path is none of the endpoints', is written in any other
    /// way than the pages write it, or the method is not the one that path takes.
    public static func request(
        method: String,
        path: String
    ) -> (endpoint: SystemPagesEndpoint, components: [String], query: [URLQueryItem])? {
        guard let match = match(path), match.endpoint.method == method else {
            return nil
        }
        return match
    }

    /// The endpoint a path is, whatever the method.
    static func match(_ path: String) -> (endpoint: SystemPagesEndpoint, components: [String], query: [URLQueryItem])? {
        if let agents = uploadAgents(path) {
            return (.uploadBackup, uploadPath, agents.map { URLQueryItem(name: agentQuery, value: $0) })
        }
        guard path.hasPrefix(root), !path.contains("#"), !path.contains("%") else {
            return nil
        }
        let parts = path.dropFirst(root.count).split(separator: "?", maxSplits: 1, omittingEmptySubsequences: false)
        let components = parts[0].split(separator: "/", omittingEmptySubsequences: false).map(String.init)
        guard !components.isEmpty, components.allSatisfy({ !$0.isEmpty }) else {
            return nil
        }
        let query = parts.count > 1 ? String(parts[1]) : nil
        if components == errorLogPath, query == nil {
            return (.errorLog, components, [])
        }
        if components == eventsPath, query == nil {
            return (.eventListeners, components, [])
        }
        if components.dropLast() == configEntryPath[...], query == nil,
           components.last?.allSatisfy(isSlugCharacter) == true {
            return (.deleteConfigEntry, components, [])
        }
        if components.count == 2, components[0] == statesComponent, query == nil, isEntityId(components[1]) {
            return (.setState, components, [])
        }
        if isSupervisorLog(components), let query, let lines = lines(of: query) {
            return (.supervisorLog, components, [URLQueryItem(name: linesQuery, value: lines)])
        }
        return nil
    }

    /// The locations a backup's upload names: at least one, and nothing else in its query. A location
    /// is called whatever its integration calls it, so its name is escaped in the path.
    private static func uploadAgents(_ path: String) -> [String]? {
        let address = root + uploadPath.joined(separator: "/")
        guard path.hasPrefix(address + "?"), let components = URLComponents(string: path),
              components.path == address, components.fragment == nil,
              let items = components.queryItems, !items.isEmpty,
              items.allSatisfy({ $0.name == agentQuery && $0.value?.isEmpty == false }) else {
            return nil
        }
        return items.compactMap(\.value)
    }

    /// `hassio/<provider>/logs` or `hassio/addons/<slug>/logs`, with `boots/<boot>` after either.
    private static func isSupervisorLog(_ components: [String]) -> Bool {
        guard components.first == supervisorComponent else {
            return false
        }
        var rest = components.dropFirst()
        if rest.first == appsComponent {
            rest = rest.dropFirst()
        }
        guard let provider = rest.first, provider != appsComponent, provider.allSatisfy(isSlugCharacter) else {
            return false
        }
        rest = rest.dropFirst()
        guard rest.first == logsComponent else {
            return false
        }
        rest = rest.dropFirst()
        if rest.isEmpty {
            return true
        }
        return rest.count == 2 && rest.first == bootsComponent && rest.last.map(isBoot) == true
    }

    /// The count of a `lines=<count>` query, and of no other.
    private static func lines(of query: String) -> String? {
        let prefix = linesQuery + "="
        guard query.hasPrefix(prefix) else {
            return nil
        }
        let count = query.dropFirst(prefix.count)
        return !count.isEmpty && count.count <= 6 && count.allSatisfy(isDigit) ? String(count) : nil
    }

    /// A startup the Supervisor keeps the log of: `0` for this one, `-1` for the one before.
    private static func isBoot(_ text: String) -> Bool {
        let digits = text.hasPrefix("-") ? text.dropFirst() : Substring(text)
        return !digits.isEmpty && digits.count <= 4 && digits.allSatisfy(isDigit)
    }

    /// `<domain>.<object id>`, each of lowercase letters, digits and `_`.
    static func isEntityId(_ text: String) -> Bool {
        let parts = text.split(separator: ".", omittingEmptySubsequences: false)
        return parts.count == 2 && parts.allSatisfy { part in
            !part.isEmpty && part.allSatisfy { $0.isASCII && ($0.isLowercase || $0.isNumber || $0 == "_") }
        }
    }

    private static func isDigit(_ character: Character) -> Bool {
        character.isASCII && character.isNumber
    }

    static func isSlugCharacter(_ character: Character) -> Bool {
        character.isASCII && (character.isLetter || character.isNumber || character == "_" || character == "-")
    }
}
