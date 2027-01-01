import HADashboardUIKit
import SwiftUI

/// The details of a log entry (`dialog-system-log-detail`), pushed from the logs page: whether a
/// custom integration logged it, its logger, file and integration, when it first and last
/// happened and how often, its messages, and the exception it carried. The bar's button copies it.
public struct DashboardLogEntryView: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardPanelNow) private var now
    @EnvironmentObject private var context: DashboardContext
    private let entry: SystemLogEntry

    public init(entry: SystemLogEntry) {
        self.entry = entry
    }

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    private var timeFormat: DashboardLogTimeFormat {
        DashboardLogTimeFormat(presenter: context.presenter, now: now ?? Date())
    }

    public var body: some View {
        HAInsetList {
            if entry.isFromCustomIntegration {
                Section {
                    Label {
                        Text(strings.logsErrorFromCustomIntegration)
                    } icon: {
                        MaterialDesignIconsImage(icon: .alertIcon, size: 20)
                            .foregroundStyle(Color.haWarningColor)
                    }
                }
            }
            Section {
                LabeledContent(strings.logsLogger, value: entry.name)
                LabeledContent(strings.logsSource, value: "\(entry.source.file):\(entry.source.line)")
                if let integration = entry.integration {
                    LabeledContent(strings.logsIntegration, value: context.presenter.integrationName(integration))
                }
            }
            Section {
                if entry.count > 0 {
                    LabeledContent(strings.logsFirstOccurred) {
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(timeFormat.string(entry.firstOccurred))
                            Text(strings.logsOccurrences(entry.count))
                                .haFont(.footnote)
                        }
                    }
                }
                LabeledContent(strings.logsLastLogged, value: timeFormat.string(entry.timestamp))
            }
            Section {
                ForEach(Array(entry.messages.enumerated()), id: \.offset) { _, message in
                    Text(message)
                        .textSelection(.enabled)
                }
            }
            if !entry.exception.isEmpty {
                Section {
                    Text(entry.exception)
                        .haFont(.footnote.monospaced())
                        .textSelection(.enabled)
                }
            }
        }
        .navigationTitle(strings.logsDetails(entry.level.title(strings)))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    UIPasteboard.general.string = copyText
                } label: {
                    Label(strings.logsCopy, systemSymbol: .docOnDoc)
                }
            }
        }
    }

    /// What the copy button puts on the pasteboard (`_copyLog`): the logger, the source, the
    /// messages and the exception.
    private var copyText: String {
        var lines = [
            "\(strings.logsLogger): \(entry.name)",
            "\(strings.logsSource): \(entry.source.file):\(entry.source.line)",
        ]
        lines.append(contentsOf: entry.messages)
        if !entry.exception.isEmpty {
            lines.append(entry.exception)
        }
        return lines.joined(separator: "\n")
    }
}

#Preview {
    NavigationStack {
        DashboardLogEntryView(entry: SystemLogEntry(
            name: "custom_components.solar.sensor",
            messages: ["Forecast not available"],
            level: .warning,
            source: ("custom_components/solar/sensor.py", 48),
            exception: "ValueError: no data",
            count: 2,
            timestamp: Date()
        ))
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
