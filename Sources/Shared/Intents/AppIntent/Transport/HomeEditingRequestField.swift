import Foundation

/// The fields the editors around the home dashboard send their commands with, each by its name on
/// the wire.
///
/// These are the only fields ``HomeEditingAppIntent`` sends: a command of theirs is refused with
/// any other, and what they save is only saved under a key that is theirs to save.
public enum HomeEditingRequestField: String, CaseIterable, Sendable {
    case key
    case value
    case urlPath = "url_path"
    case force
    case endpoint
    case method

    /// The one page of the Supervisor's the editors read: the apps that have a page of their own.
    private static let supervisorEndpoint = "/ingress/panels"

    /// What a command of the editors may be sent with, all of which it needs but the address of
    /// the default dashboard. `nil` for a command that is not theirs.
    public static func fields(of command: DashboardServerCommand) -> Set<HomeEditingRequestField>? {
        switch command {
        case .panels: []
        case .frontendSystemData: [.key]
        case .setFrontendSystemData: [.key, .value]
        case .dashboardConfiguration: [.urlPath, .force]
        case .supervisorAPI: [.endpoint, .method]
        default: nil
        }
    }

    /// The field a command may go without: the default dashboard has no address to send.
    private static func optionalField(of command: DashboardServerCommand) -> HomeEditingRequestField? {
        command == .dashboardConfiguration ? .urlPath : nil
    }

    /// Whether a command may be sent with these fields: they are exactly the command's, what is
    /// read is under a key the editors read (or at the one address of the Supervisor's), and what
    /// is saved is a whole set of settings under a key they save.
    public static func allows(_ command: DashboardServerCommand, fields: [String: Any]) -> Bool {
        guard let rule = Self.fields(of: command) else {
            return false
        }
        let names = fields.keys.map(HomeEditingRequestField.init(rawValue:))
        let sent = Set(names.compactMap { $0 })
        let missing = rule.subtracting(sent).subtracting([optionalField(of: command)].compactMap { $0 })
        guard !names.contains(nil), sent.isSubset(of: rule), missing.isEmpty else {
            return false
        }
        let key = (fields[HomeEditingRequestField.key.rawValue] as? String)
            .flatMap(HomeEditingFrontendDataKey.init(rawValue:))
        switch command {
        case .frontendSystemData:
            return key.map(HomeEditingFrontendDataKey.readable.contains) == true
        case .setFrontendSystemData:
            return key.map(HomeEditingFrontendDataKey.writable.contains) == true
                && fields[HomeEditingRequestField.value.rawValue] is [String: Any]
        case .supervisorAPI:
            return fields[HomeEditingRequestField.endpoint.rawValue] as? String == supervisorEndpoint
                && fields[HomeEditingRequestField.method.rawValue] as? String == "get"
        default:
            return true
        }
    }
}
