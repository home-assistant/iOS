import HADashboardUIKit
import SwiftUI

/// The bar a run is picked from, over a traces page: the run before, the runs by when they
/// started with how each ended (`ha-trace-picker`), and the run after.
struct DashboardTraceRunPicker: View {
    @Environment(\.dashboardAutomationsStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    let runs: [AutomationTraceSummary]
    let runId: String?
    let canPickOlder: Bool
    let canPickNewer: Bool
    let onPickOlder: () -> Void
    let onPickNewer: () -> Void
    let onPick: (String) -> Void

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.one) {
            Button(action: onPickOlder) {
                MaterialDesignIconsImage(icon: .rayEndArrowIcon, size: 24)
            }
            .disabled(!canPickOlder)
            .accessibilityLabel(strings.traces.olderTrace)
            Menu {
                Picker(strings.traces.selectTrace, selection: Binding(get: { runId ?? "" }, set: onPick)) {
                    ForEach(runs) { run in
                        VStack {
                            Text(context.presenter.dateTimeWithSecondsText(run.start))
                            Text(strings.traces.pickerDescription(of: run))
                        }
                        .tag(run.runId)
                    }
                }
            } label: {
                HStack {
                    Text(title)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    Spacer(minLength: DesignSystem.Spaces.half)
                    MaterialDesignIconsImage(icon: .chevronDownIcon, size: 20)
                }
                .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
                .frame(maxWidth: .infinity, minHeight: 40)
                .background(Color(uiColor: .secondarySystemFill), in: Capsule())
            }
            .accessibilityLabel(strings.traces.selectTrace)
            Button(action: onPickNewer) {
                MaterialDesignIconsImage(icon: .rayStartArrowIcon, size: 24)
            }
            .disabled(!canPickNewer)
            .accessibilityLabel(strings.traces.newerTrace)
        }
        .haTextTint()
        .padding(.horizontal, DesignSystem.Spaces.two)
        .padding(.vertical, DesignSystem.Spaces.one)
    }

    private var title: String {
        runs.first { $0.runId == runId }.map { context.presenter.dateTimeWithSecondsText($0.start) } ?? runId ?? ""
    }
}

#Preview {
    DashboardTraceRunPicker(
        runs: AutomationTraceSummary.list(
            from: DashboardTracePreviewFixtures.list(domain: .automation, itemId: "1700000000001")
        ),
        runId: nil,
        canPickOlder: true,
        canPickNewer: false,
        onPickOlder: {},
        onPickNewer: {},
        onPick: { _ in }
    )
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
