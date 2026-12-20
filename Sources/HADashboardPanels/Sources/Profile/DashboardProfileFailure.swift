import Foundation

/// What the profile says when the server turned something down: what failed, and the server's
/// words for why.
struct DashboardProfileFailure: Identifiable {
    let id = UUID()
    let title: String
    let message: String?
}
