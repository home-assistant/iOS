import HADashboardUIKit
import SwiftUI

/// What the logbook says a run, or one of its steps, did (`ha-trace-logbook`, and the logbook tab
/// of `ha-trace-path-details`): the entries as the activity page lists them, and the note that not
/// all of them may be the run's.
struct DashboardTraceLogbookView: View {
    @Environment(\.dashboardAutomationsStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    /// The entries, oldest first.
    let entries: [HADashboardValue]
    let domain: AutomationsItemDomain
    let now: Date

    var body: some View {
        if entries.isEmpty {
            Text(strings.traces.pathNoLogbookEntries)
                .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                // The activity page lists newest first.
                DashboardLogbookDays(events: entries.reversed(), now: now) { entry in
                    if let entityId = entry["entity_id"]?.stringValue {
                        context.perform(.moreInfo(entityId: entityId))
                    }
                }
                HAInputHelperText(strings.traces.logbookNote(domain))
            }
        }
    }
}

#Preview {
    ScrollView {
        DashboardTraceLogbookView(
            entries: [
                ["when": .number(Date().timeIntervalSince1970 - 60), "entity_id": "light.ceiling", "state": "on"],
            ],
            domain: .automation,
            now: Date()
        )
        .padding()
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
