#if os(tvOS)
extension HADashboardAction {
    /// Whether all the action does is show an entity's details.
    var opensDetails: Bool {
        if case .moreInfo = self {
            return true
        }
        return false
    }
}
#endif
