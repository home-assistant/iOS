import HADashboardUIKit
import SwiftUI

/// Something the server finds wrong with an item of the energy configuration
/// (`ha-energy-validation-result`): a warning with what it is called, what it says, and the
/// entities it is about.
struct DashboardEnergyConfigIssueView: View {
    @Environment(\.dashboardsStrings) private var allStrings
    let issue: EnergyConfigIssue

    var body: some View {
        let strings = allStrings.energy
        let lines = [strings.description(of: issue)] + issue.affectedEntities.map { "• " + $0.text }
        HAAlertView(
            lines.filter { !$0.isEmpty }.joined(separator: "\n"),
            title: strings.title(of: issue),
            alertType: .warning
        )
    }
}

#Preview {
    DashboardEnergyConfigIssueView(issue: EnergyConfigIssue(
        type: "entity_unavailable",
        affectedEntities: [.init(entityId: "sensor.gas_meter", detail: "unavailable")]
    ))
    .padding()
}
