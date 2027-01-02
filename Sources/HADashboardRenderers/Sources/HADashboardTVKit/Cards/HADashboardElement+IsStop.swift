#if os(tvOS)
extension HADashboardElement {
    /// Whether the remote stops on the element: whether there is anything selecting it could do.
    var isStop: Bool {
        switch kind {
        case .conditional, .unknown:
            false
        case .serviceButton:
            call != nil
        case .icon, .image, .stateBadge, .stateIcon, .stateLabel:
            entity != nil || tapAction?.isActionable == true
        }
    }
}
#endif
