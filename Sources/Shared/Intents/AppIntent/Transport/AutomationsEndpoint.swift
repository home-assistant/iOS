import Foundation

/// The REST endpoints the automation, script and scene editors reach, under `/api/`, as the
/// frontend reaches them: a stored configuration is read, written and deleted at
/// `config/<automation|script|scene>/config/<id>`.
///
/// These are the only paths ``AutomationsRESTAppIntent`` sends anything to.
public enum AutomationsEndpoint: String, CaseIterable, Sendable {
    /// `config/automation/config/<id>`.
    case automation
    /// `config/script/config/<object id>`.
    case script
    /// `config/scene/config/<id>`.
    case scene

    /// What stands before and after the kind in a configuration's path.
    static let configComponent = "config"

    /// A request the editors may send: which endpoint it is, how it is sent and the path's
    /// components with the id as it is (not percent-encoded: the client encodes it), or `nil` when
    /// the path is none of the endpoints', carries a query, or the method is none of `GET`, `POST`
    /// and `DELETE`.
    ///
    /// The id is one component of the path, percent-encoded as the pages write it. One that would
    /// not stay one component (a slash in it, `.` or `..`) is refused.
    public static func request(
        method: String,
        path: String
    ) -> (endpoint: AutomationsEndpoint, method: HomeAssistantRESTClient.Method, components: [String])? {
        guard let restMethod = HomeAssistantRESTClient.Method(rawValue: method),
              !path.contains("?"), !path.contains("#"), !path.hasPrefix("/") else {
            return nil
        }
        let parts = path.split(separator: "/", omittingEmptySubsequences: false).map(String.init)
        guard parts.count == 4, parts[0] == configComponent, parts[2] == configComponent,
              let endpoint = AutomationsEndpoint(rawValue: parts[1]),
              let id = parts[3].removingPercentEncoding, isId(id) else {
            return nil
        }
        return (endpoint, restMethod, [configComponent, endpoint.rawValue, configComponent, id])
    }

    /// Whether an id stays one component of a path, whatever is in it.
    static func isId(_ id: String) -> Bool {
        !id.isEmpty && id != "." && id != ".." && !id.contains("/") && !id.contains("\\")
            && !id.unicodeScalars.contains(where: CharacterSet.controlCharacters.contains)
    }
}
