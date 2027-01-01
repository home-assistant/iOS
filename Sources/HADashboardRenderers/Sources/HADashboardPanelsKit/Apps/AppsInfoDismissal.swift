import HADashboardUIKit

/// Whether the user asked not to be told about apps again on a server without the Supervisor
/// (`apps_info_dismissed` of the frontend's `core` user data), which takes the Apps row out of the
/// settings there.
@MainActor
public enum AppsInfoDismissal {
    static let field = "apps_info_dismissed"

    /// Whether it was dismissed; `nil` when the server does not say.
    public static func isDismissed(host: some DashboardPanelsHost) async -> Bool? {
        guard case let .success(answer) = await host.profile(.userData(.core)) else {
            return nil
        }
        return answer["value"]?[field]?.boolValue == true
    }

    /// Remembers it, with the rest of the user's data as it is. That data is read first, and
    /// nothing is saved when it cannot be: saving replaces all of it.
    static func save(host: some DashboardPanelsHost) async -> Result<HADashboardValue, DashboardPanelError> {
        switch await host.profile(.userData(.core)) {
        case let .success(answer):
            var saved = answer["value"]?.objectValue ?? [:]
            saved[field] = true
            return await host.profile(.saveUserData(.core, .object(saved)))
        case let .failure(failure):
            return .failure(failure)
        }
    }
}
