import HADashboardUIKit
import SwiftUI

/// A run's timeline (`ha-trace-timeline` over `hat-trace-timeline`): what triggered, each step,
/// what the logbook says happened in between and how the run ended, a line each with its dot. A
/// line about a step picks the step.
struct DashboardTraceTimelineView: View {
    @Environment(\.dashboardAutomationsStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    let entries: [AutomationTraceTimelineEntry]
    let domain: AutomationsItemDomain
    let selectedPath: String?
    /// The paths that can be picked: the steps whose details can be read.
    let pickablePaths: Set<String>
    let onPick: (String) -> Void
    let onOpenChild: (AutomationTraceID) -> Void
    @State private var unfolded: Set<Int> = []

    private enum Constants {
        static let iconSize: CGFloat = 20
        static let iconColumn: CGFloat = 28
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(entries) { entry in
                line(entry)
            }
            if entries.contains(where: { $0.kind == .logbook }) {
                HAInputHelperText(strings.traces.logbookNote(domain))
                    .padding(.top, DesignSystem.Spaces.one)
            }
        }
        .padding(DesignSystem.Spaces.two)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func line(_ entry: AutomationTraceTimelineEntry) -> some View {
        HStack(alignment: .top, spacing: DesignSystem.Spaces.one) {
            VStack(spacing: 0) {
                if let icon = entry.icon {
                    MaterialDesignIconsImage(icon: Self.icon(icon), size: Constants.iconSize)
                        .foregroundStyle(entry.isError ? Color.haErrorColor : Color.haPrimary)
                        .opacity(entry.isDisabled ? 0.5 : 1)
                }
                if entry.kind != .footer {
                    Rectangle()
                        .fill(Color(uiColor: .separator))
                        .frame(width: 2)
                        .frame(maxHeight: .infinity)
                }
            }
            .frame(width: Constants.iconColumn)
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                // Only what happened picks the step: a button in another's label is not reliably tapped.
                if let path = entry.path, pickablePaths.contains(path) {
                    Button {
                        onPick(path)
                    } label: {
                        lines(entry)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(path == selectedPath ? .isSelected : [])
                } else {
                    lines(entry)
                }
                if !entry.moreLines.isEmpty {
                    if unfolded.contains(entry.id) {
                        ForEach(Array(entry.moreLines.enumerated()), id: \.offset) { _, text in
                            Text(text)
                        }
                    } else {
                        Button(strings.traces.showMoreItems(entry.moreLines.count)) {
                            unfolded.insert(entry.id)
                        }
                        .haFont(.footnote)
                    }
                }
                if let detail = entry.detail, !detail.isEmpty {
                    Text(detail)
                        .foregroundStyle(Color.haErrorColor)
                        .padding(.top, DesignSystem.Spaces.one)
                }
                if let child = entry.child {
                    Button(DashboardTraceChildLink.title(of: child, context: context, strings: strings.traces)) {
                        onOpenChild(child)
                    }
                }
            }
            .padding(.bottom, DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func lines(_ entry: AutomationTraceTimelineEntry) -> some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
            ForEach(Array(entry.lines.enumerated()), id: \.offset) { index, text in
                Text(index == entry.lines.count - 1 && entry.isDisabled ? "\(text) \(strings.traces.disabled)" : text)
                    .haFont(entry.kind == .timePassed ? .footnote : .body)
                    .foregroundStyle(lineColor(entry))
                    .fontWeight(entry.path != nil && entry.path == selectedPath ? .semibold : .regular)
            }
        }
    }

    private func lineColor(_ entry: AutomationTraceTimelineEntry) -> Color {
        if entry.isError {
            return .haErrorColor
        }
        return Color(uiColor: entry.kind == .timePassed || entry.isDisabled ? .secondaryLabel : .label)
    }

    static func icon(_ icon: AutomationTraceTimelineIcon) -> MaterialDesignIcons {
        switch icon {
        case .circle: .circleIcon
        case .circleOff: .circleOffOutlineIcon
        case .record: .recordCircleOutlineIcon
        case .circleOutline: .circleOutlineIcon
        case .progressClock: .progressClockIcon
        case .progressWrench: .progressWrenchIcon
        case .alertCircle: .alertCircleIcon
        }
    }
}

#Preview {
    ScrollView {
        DashboardTraceTimelineView(
            entries: [
                AutomationTraceTimelineEntry(
                    id: 0,
                    kind: .step(path: "trigger/0"),
                    icon: .circle,
                    lines: ["Triggered by the sun at December 21, 2026 at 8:46:12 AM"]
                ),
                AutomationTraceTimelineEntry(
                    id: 1,
                    kind: .step(path: "action/0"),
                    icon: .record,
                    lines: ["Turn on lights"]
                ),
                AutomationTraceTimelineEntry(id: 2, kind: .timePassed, icon: nil, lines: ["5 seconds later"]),
                AutomationTraceTimelineEntry(
                    id: 3,
                    kind: .footer,
                    icon: .alertCircle,
                    lines: ["Stopped because an error was encountered"],
                    isError: true,
                    detail: "Entity not found"
                ),
            ],
            domain: .automation,
            selectedPath: "action/0",
            pickablePaths: ["trigger/0", "action/0"],
            onPick: { _ in },
            onOpenChild: { _ in }
        )
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
