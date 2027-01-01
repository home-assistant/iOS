import HADashboardUIKit

/// What a row says of one thing in a card's configuration: an entity, a feature, a card, a condition.
struct DashboardConfigItem {
    let title: String
    var subtitle: String?
    var icon: MaterialDesignIcons?
    /// Whether the subtitle says that something is wrong with it.
    var isProblem = false
}
