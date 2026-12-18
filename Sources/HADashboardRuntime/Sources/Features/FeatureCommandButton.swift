/// One button of a feature that is a row of commands (a vacuum's, a mower's, a counter's) as the
/// entity is now: what it looks like, what it says, whether it can be used, and the action a tap
/// performs on the entity's own domain.
public struct FeatureCommandButton: Equatable {
    /// The command, by the name the feature's configuration gives it.
    public let id: String
    public let icon: MaterialDesignIcons
    public let label: String
    public let service: Service
    public let isDisabled: Bool

    public init(id: String, icon: MaterialDesignIcons, label: String, service: Service, isDisabled: Bool) {
        self.id = id
        self.icon = icon
        self.label = label
        self.service = service
        self.isDisabled = isDisabled
    }

    public static func == (lhs: FeatureCommandButton, rhs: FeatureCommandButton) -> Bool {
        lhs.id == rhs.id && lhs.icon.name == rhs.icon.name && lhs.label == rhs.label
            && lhs.service == rhs.service && lhs.isDisabled == rhs.isDisabled
    }
}
