/// The ways a fan can turn: the values of its `direction` attribute.
public enum FanDirection: String, CaseIterable {
    case forward
    case reverse

    public var icon: MaterialDesignIcons {
        switch self {
        case .forward: .rotateRightIcon
        case .reverse: .rotateLeftIcon
        }
    }
}
