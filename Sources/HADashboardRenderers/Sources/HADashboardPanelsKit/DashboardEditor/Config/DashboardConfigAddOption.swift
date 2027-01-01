import HADashboardRuntimeKit
import HADashboardUIKit

/// Something a list of a card's configuration can be given, and what it starts as.
struct DashboardConfigAddOption: Identifiable {
    let id: String
    let title: String
    let value: HADashboardValue
}
