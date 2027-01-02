import Foundation

/// What a machine page says in an alert with one button: a failure with the title the frontend
/// gives it, or a notice.
struct DashboardMachineNotice: Equatable {
    var title: String
    var message: String?
}
