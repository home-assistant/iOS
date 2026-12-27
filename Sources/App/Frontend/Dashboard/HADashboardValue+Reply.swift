import Shared

extension HADashboardValue {
    /// Reads a server's JSON reply away from the main actor: a home's registries can hold thousands of
    /// entities, and reading them there stops the animation of the page that asks for them.
    ///
    /// - Parameter read: what reads the text, for the tests to see where that happens.
    /// - Returns: the reply; `.null` when there is none, or when it isn't JSON.
    nonisolated static func reading(
        reply: String?,
        with read: @Sendable (String?) -> HADashboardValue? = { HADashboardValue(jsonText: $0) }
    ) async -> HADashboardValue {
        read(reply) ?? .null
    }
}
