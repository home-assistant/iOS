import Foundation

/// A record of an object field while it is edited: which one, `nil` for one that is added.
struct DashboardObjectDraft: Identifiable {
    let id = UUID()
    let index: Int?
    let data: [String: HADashboardValue]
}
