/// One button of an `area-controls` feature as the area is now: every entity of a kind in the
/// area, or one entity the feature names.
public struct AreaControlButton: Equatable, Sendable {
    /// The kind of entity the button works, `nil` for a button of one entity.
    public let control: AreaControlDomain?
    /// The entities a tap toggles: those of the kind in the area, or the one entity.
    public let entityIds: [String]
    /// The state they are in together: one entity's own, or the group's.
    public let state: String
    /// Whether the button is drawn as on: what its first entity would be in that state.
    public let isActive: Bool

    public init(control: AreaControlDomain?, entityIds: [String], state: String, isActive: Bool) {
        self.control = control
        self.entityIds = entityIds
        self.state = state
        self.isActive = isActive
    }

    /// Tells the buttons of one feature apart.
    public var id: String {
        control?.rawValue ?? entityIds.first ?? ""
    }
}
