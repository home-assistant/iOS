import Foundation

/// The REST endpoints the native data entry flows reach, under `/api/`, as the frontend reaches
/// them: a config flow, an options flow, a config subentry flow and a repair are started at their
/// endpoint and their steps are read, answered and stopped at `<endpoint>/<flow id>`; the flow
/// handlers are listed at theirs, of a type.
///
/// These are the only paths ``DataEntryFlowAppIntent`` sends anything to.
public enum DataEntryFlowEndpoint: String, CaseIterable, Sendable {
    case configFlow = "config/config_entries/flow"
    case optionsFlow = "config/config_entries/options/flow"
    case subentriesFlow = "config/config_entries/subentries/flow"
    case repairsFlow = "repairs/issues/fix"
    case flowHandlers = "config/config_entries/flow_handlers"

    /// The types of flow handler that are listed: `?type=integration` or `?type=helper`.
    public static let handlerTypes: Set<String> = ["integration", "helper"]

    /// The methods a request is sent with.
    public static let methods: Set<String> = ["GET", "POST", "DELETE"]

    /// A request the flows may send: the path's components and query, or `nil` when the path is
    /// none of the endpoints', or the method not one that path takes.
    ///
    /// - A flow is started with `POST <endpoint>`.
    /// - Its step is read with `GET`, answered with `POST` and stopped with `DELETE`
    ///   `<endpoint>/<flow id>`, the id being letters, digits, `_` and `-`.
    /// - The handlers are read with `GET config/config_entries/flow_handlers?type=<type>`.
    public static func request(method: String, path: String) -> (components: [String], query: [URLQueryItem])? {
        guard methods.contains(method), let parts = URLComponents(string: path) else {
            return nil
        }
        let query = parts.queryItems ?? []
        let route = parts.path
        if route == flowHandlers.rawValue {
            guard method == "GET", query.count == 1, query.first?.name == "type",
                  let type = query.first?.value, handlerTypes.contains(type) else {
                return nil
            }
            return (route.split(separator: "/").map(String.init), query)
        }
        guard query.isEmpty else {
            return nil
        }
        for endpoint in allCases where endpoint != .flowHandlers {
            if route == endpoint.rawValue {
                return method == "POST" ? (route.split(separator: "/").map(String.init), []) : nil
            }
            let prefix = endpoint.rawValue + "/"
            if route.hasPrefix(prefix) {
                let flowId = route.dropFirst(prefix.count)
                guard !flowId.isEmpty, flowId.allSatisfy(isFlowIdCharacter) else {
                    return nil
                }
                return (endpoint.rawValue.split(separator: "/").map(String.init) + [String(flowId)], [])
            }
        }
        return nil
    }

    private static func isFlowIdCharacter(_ character: Character) -> Bool {
        character.isASCII && (character.isLetter || character.isNumber || character == "_" || character == "-")
    }
}
