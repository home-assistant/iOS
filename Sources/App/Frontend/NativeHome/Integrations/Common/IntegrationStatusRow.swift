import HADashboardPanelsKit
import SwiftUI

/// The status at the top of a panel's dashboard (the frontend's `network-status` card): a disc
/// with a check, a warning or an error, what the status is called, a line under it, and the
/// integration's mark.
struct IntegrationStatusRow: View {
    enum Level {
        case online
        case warning
        case offline
    }

    let level: Level
    let status: String
    let detail: String
    /// The integration whose brand icon closes the row; `nil` for none.
    var domain: String?

    var body: some View {
        IntegrationStatusLabel(level: level, status: status, detail: detail, domain: domain)
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
            .haThemedText()
            .background(Color.haCardBackground)
    }
}

#Preview {
    HAGroupedList {
        IntegrationStatusRow(level: .warning, status: "Warning", detail: "1/2 devices online")
    }
    .padding()
}
