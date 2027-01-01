import HADashboardUIKit
import SwiftUI

/// The time block the block editor is open on: one of the week, or a new one.
struct RegistriesScheduleBlockTarget: Identifiable, Equatable {
    /// The block being edited, `nil` for a new one.
    let source: RegistriesScheduleBlockRef?

    var id: String {
        source.map { "\($0.day.rawValue)-\($0.index)" } ?? "new"
    }
}
