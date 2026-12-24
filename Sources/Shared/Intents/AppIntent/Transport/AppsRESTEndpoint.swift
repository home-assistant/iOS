import Foundation

/// The paths of the server's REST API the Apps pages read, under `/api/`, as the frontend reads
/// them (`src/data/hassio/addon.ts`): text the Supervisor keeps of an app. `{slug}` stands for the
/// app's slug.
///
/// These are the only paths ``AppsRESTAppIntent`` asks for, each with `GET`.
public enum AppsRESTEndpoint: String, CaseIterable, Sendable {
    /// An app's changelog, as Markdown.
    case changelog = "hassio/addons/{slug}/changelog"
    /// An app's documentation, as Markdown.
    case documentation = "hassio/addons/{slug}/documentation"

    private static let slugPlaceholder = "{slug}"

    /// The endpoint a path is, with the app's slug. `nil` for any other path, a slug that is not
    /// one, or a path with a query.
    public static func endpoint(path: String) -> (endpoint: AppsRESTEndpoint, slug: String)? {
        let parts = path.split(separator: "/", omittingEmptySubsequences: false).map(String.init)
        guard parts.count == 4, parts[0] == "hassio", parts[1] == "addons",
              AppsSupervisorEndpoint.isSlug(parts[2]) else {
            return nil
        }
        let pattern = [parts[0], parts[1], slugPlaceholder, parts[3]].joined(separator: "/")
        return AppsRESTEndpoint(rawValue: pattern).map { ($0, parts[2]) }
    }

    /// The path's parts, for the app with a slug.
    public func components(slug: String) -> [String] {
        rawValue.replacingOccurrences(of: Self.slugPlaceholder, with: slug).split(separator: "/").map(String.init)
    }
}
