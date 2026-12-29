import Foundation

/// The REST endpoints the registries' pages reach, under `/api/`, as the frontend reaches them: an
/// integration's entry is deleted and reloaded at its own path, and a picture for an area or a
/// person is uploaded as a form.
///
/// These are the only paths ``RegistriesRESTAppIntent`` sends anything to.
public enum RegistriesEndpoint: String, CaseIterable, Sendable {
    /// `DELETE config/config_entries/entry/<entry id>`.
    case deleteConfigEntry = "delete_config_entry"
    /// `POST config/config_entries/entry/<entry id>/reload`.
    case reloadConfigEntry = "reload_config_entry"
    /// `POST image/upload`, with the picture as the `file` part of a multipart form.
    case uploadImage = "upload_image"

    /// What the path of an integration's entry starts with, its id following.
    static let configEntryPath = ["config", "config_entries", "entry"]
    /// What follows an entry's id to reload it.
    static let reloadComponent = "reload"
    /// Where a picture is uploaded.
    static let imageUploadPath = ["image", "upload"]

    /// The method the endpoint takes.
    public var method: String {
        switch self {
        case .deleteConfigEntry: "DELETE"
        case .reloadConfigEntry, .uploadImage: "POST"
        }
    }

    /// Whether the endpoint is sent a file, and nothing without one.
    public var takesFile: Bool {
        self == .uploadImage
    }

    /// A request the registries' pages may send: which endpoint it is and the path's components,
    /// or `nil` when the path is none of the endpoints', carries a query, or the method is not the
    /// one that path takes. An entry's id is letters, digits, `_` and `-`.
    public static func request(method: String, path: String) -> (endpoint: RegistriesEndpoint, components: [String])? {
        guard let parts = URLComponents(string: path), parts.query == nil, parts.fragment == nil,
              !path.hasPrefix("/"), !path.hasSuffix("/"), !path.contains("//") else {
            return nil
        }
        let components = parts.path.split(separator: "/").map(String.init)
        let endpoint: RegistriesEndpoint
        if components == imageUploadPath {
            endpoint = .uploadImage
        } else if components.starts(with: configEntryPath), components.count > configEntryPath.count,
                  components[configEntryPath.count].allSatisfy(isIdCharacter) {
            let rest = components.dropFirst(configEntryPath.count + 1)
            if rest.isEmpty {
                endpoint = .deleteConfigEntry
            } else if Array(rest) == [reloadComponent] {
                endpoint = .reloadConfigEntry
            } else {
                return nil
            }
        } else {
            return nil
        }
        return endpoint.method == method ? (endpoint, components) : nil
    }

    private static func isIdCharacter(_ character: Character) -> Bool {
        character.isASCII && (character.isLetter || character.isNumber || character == "_" || character == "-")
    }
}
