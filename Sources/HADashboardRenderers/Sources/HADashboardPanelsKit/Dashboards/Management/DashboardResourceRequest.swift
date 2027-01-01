import Foundation
import HADashboardUIKit

/// What the resource's dialog was opened for: a resource to change, or `nil` for a new one.
struct DashboardResourceRequest: Identifiable, Equatable {
    let id = UUID()
    var resource: DashboardResource?
}
