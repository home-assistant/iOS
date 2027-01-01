import HADashboardUIKit
import SwiftUI

/// An entry of the logs page (`system-log-card`'s item): its first message, and under it when it
/// was logged, how severe it is, which integration logged it, and how often.
struct DashboardLogEntryRow: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @EnvironmentObject private var context: DashboardContext
    let entry: SystemLogEntry
    let timeFormat: DashboardLogTimeFormat

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(entry.messages.first ?? entry.name)
                .haTextStyle(.primary)
                .lineLimit(2)
            supporting
                .haFont(.subheadline)
                .haTextStyle(.secondary)
                .lineLimit(3)
        }
        .haThemedFont()
    }

    /// "12:00:00 – (ERROR) Philips Hue - message first occurred at 09:00:00 and shows up 4 times"
    private var supporting: Text {
        var text = Text(verbatim: "\(timeFormat.string(entry.timestamp)) – (")
            + Text(entry.level.title(strings)).foregroundColor(entry.level.color)
            + Text(verbatim: ") \(source)")
        if entry.count > 1 {
            let first = timeFormat.string(entry.firstOccurred)
            text = text + Text(verbatim: " - \(strings.logsMultipleMessages(first, entry.count))")
        }
        return text
    }

    private var source: String {
        guard let integration = entry.integration else {
            return entry.source.file
        }
        let name = context.presenter.integrationName(integration)
        return entry.isFromCustomIntegration ? "\(name) (\(strings.logsCustomIntegration))" : name
    }
}

#Preview {
    List {
        DashboardLogEntryRow(
            entry: SystemLogEntry(
                name: "homeassistant.components.hue.light",
                messages: ["Unable to reach bridge"],
                level: .error,
                source: ("components/hue/light.py", 112),
                count: 3,
                timestamp: Date()
            ),
            timeFormat: DashboardLogTimeFormat(presenter: DashboardPreviewFixtures.context.presenter, now: Date())
        )
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
