import Foundation
import HADashboardRuntimeKit

/// A favourite in the list that edits them, told apart from one of the same value while it is
/// dragged.
struct DashboardFavoriteItem: Identifiable, Equatable {
    let id = UUID()
    let value: HADashboardValue
}
