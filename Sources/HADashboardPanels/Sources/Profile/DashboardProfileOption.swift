import Foundation

/// One of the values a profile row offers: what is saved for it, what it is called, and a line
/// under the name (how it writes a number or a date, or what it resolves to).
struct DashboardProfileOption: Equatable, Hashable, Identifiable {
    /// What is saved when it is picked.
    let id: String
    let title: String
    var detail: String?
}
