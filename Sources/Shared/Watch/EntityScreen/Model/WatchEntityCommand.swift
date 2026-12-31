import Foundation

/// One action call for the server, and what the entity is expected to say afterwards.
public struct WatchEntityCommand: Equatable {
    public var domain: String
    public var service: String
    /// The action's data, without the entity. Values are what JSON can hold.
    public var data: [String: AnyHashable]
    /// The state to show until the server confirms it, so a control answers at once.
    public var expectedState: String?
    /// The attributes to show until the server confirms them.
    public var expectedAttributes: [String: AnyHashable]

    public init(
        domain: String,
        service: String,
        data: [String: AnyHashable] = [:],
        expectedState: String? = nil,
        expectedAttributes: [String: AnyHashable] = [:]
    ) {
        self.domain = domain
        self.service = service
        self.data = data
        self.expectedState = expectedState
        self.expectedAttributes = expectedAttributes
    }

    /// The data as the REST call takes it.
    public var payload: [String: Any] {
        data.mapValues(\.base)
    }

    /// The same call with one more value: the code typed for an alarm, the text typed for a field.
    public func adding(_ key: String, _ value: AnyHashable) -> WatchEntityCommand {
        var copy = self
        copy.data[key] = value
        return copy
    }
}
