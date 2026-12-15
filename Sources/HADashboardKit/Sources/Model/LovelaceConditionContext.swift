import Foundation

/// What a condition is checked against: the states, the screen and the user.
public struct LovelaceConditionContext {
    /// The state of an entity, `nil` when there is no such entity.
    public var state: (_ entityId: String) -> String?
    /// The value of an entity's attribute as text, `nil` when it has none.
    public var attribute: (_ entityId: String, _ attribute: String) -> String?
    /// How many columns of sections the view has room for. `nil` when not laid out yet, which
    /// lets every `view_columns` condition through, as the frontend does.
    public var viewColumns: Int?
    /// The window's width in points, for `screen` conditions.
    public var screenWidth: Double?
    public var userId: String?
    /// The entity a condition without one of its own is about: the card's.
    public var entityId: String?

    public init(
        state: @escaping (_ entityId: String) -> String?,
        attribute: @escaping (_ entityId: String, _ attribute: String) -> String? = { _, _ in nil },
        viewColumns: Int? = nil,
        screenWidth: Double? = nil,
        userId: String? = nil,
        entityId: String? = nil
    ) {
        self.state = state
        self.attribute = attribute
        self.viewColumns = viewColumns
        self.screenWidth = screenWidth
        self.userId = userId
        self.entityId = entityId
    }
}
