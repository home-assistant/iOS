import Shared

extension HADashboardValue {
    /// Reads a server's JSON reply away from the main actor: a home's registries can hold thousands of
    /// entities, and reading them there stops the animation of the page that asks for them.
    ///
    /// - Returns: the reply; `.null` when there is none, or when it isn't JSON.
    nonisolated static func reading(reply: String?) async -> HADashboardValue {
        HADashboardValue(jsonText: reply) ?? .null
    }
}
