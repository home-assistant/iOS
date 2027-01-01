import HADashboardUIKit
import SwiftUI

/// The details of a step of a run (`ha-trace-path-details`): what ran there and when, what it
/// answered and what went wrong, then the step as it is written, the variables it changed, and
/// what the logbook says happened from it to the next step.
struct DashboardTraceStepDetailsView: View {
    @Environment(\.dashboardAutomationsStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    let trace: AutomationTrace
    let path: String
    /// What the logbook says the run did, oldest first.
    let logbook: [HADashboardValue]
    let now: Date
    let onOpenChild: (AutomationTraceID) -> Void
    @State private var tab = AutomationTraceStepTab.stepConfig

    var body: some View {
        let details = AutomationTraceStepDetails(trace: trace, path: path, strings: strings.traces) { value, kind in
            context.automationDescriber(strings.elements).describe(value, kind: kind)
        }
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
            if details.showsNotTriggeredNotice {
                HAAlertView(strings.traces.pathNotTriggered, alertType: .info)
            }
            if let message = details.message {
                Text(message)
            }
            ForEach(details.parts) { part in
                self.part(part)
            }
            Picker(strings.traces.tabDetails, selection: $tab) {
                ForEach(AutomationTraceStepTab.tabs, id: \.self) { tab in
                    Text(strings.traces.tab(tab)).tag(tab)
                }
            }
            .pickerStyle(.segmented)
            switch tab {
            case .stepConfig, .unknown:
                if let config = details.config {
                    HACodeText(DashboardTraceYAML.text(config))
                } else {
                    Text(strings.traces.pathUnableToFindConfig)
                }
            case .changedVariables:
                changedVariables(details)
            case .logbook:
                stepLogbook
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func part(_ part: AutomationTraceStepPart) -> some View {
        let traces = strings.traces
        if part.isDisabled {
            Text(traces.pathDisabledStep)
        } else {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                if let heading = part.heading {
                    Text(heading)
                        .haFont(part.isMainHeading ? .title3.weight(.semibold) : .headline)
                }
                if let iteration = part.iteration {
                    Text(traces.pathIteration(iteration))
                        .haFont(.subheadline.weight(.semibold))
                }
                if let condition = part.nestedCondition {
                    Text(condition)
                        .haTextStyle(.secondary)
                }
                Text(traces.pathExecuted(context.presenter.dateTimeWithSecondsText(part.executed)))
                if let child = part.child {
                    Button(DashboardTraceChildLink.title(of: child, context: context, strings: traces)) {
                        onOpenChild(child)
                    }
                }
                if let error = part.error {
                    Text(traces.pathError(error))
                        .foregroundStyle(Color.haErrorColor)
                }
                if !part.templateErrors.isEmpty {
                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                        Text(traces.pathTemplateErrors)
                        ForEach(part.templateErrors, id: \.self) { error in
                            Text("• \(error)")
                        }
                    }
                    .foregroundStyle(Color.haErrorColor)
                }
                if let result = part.result {
                    Text(traces.pathResult)
                    HACodeText(DashboardTraceYAML.text(result))
                }
                if let rest = part.rest {
                    HACodeText(DashboardTraceYAML.text(rest))
                }
                if let entityId = part.tracedEntityId {
                    HACodeText(traces.pathEntity(entityId))
                }
            }
        }
    }

    @ViewBuilder
    private func changedVariables(_ details: AutomationTraceStepDetails) -> some View {
        if details.variables.isEmpty {
            Text(strings.traces.pathStepNotExecuted)
        } else {
            ForEach(details.variables) { run in
                if let iteration = run.iteration {
                    Text(strings.traces.pathIteration(iteration))
                }
                if let variables = run.variables {
                    HACodeText(DashboardTraceYAML.text(variables))
                } else {
                    Text(strings.traces.pathNoVariablesChanged)
                }
            }
        }
    }

    @ViewBuilder
    private var stepLogbook: some View {
        if let entries = AutomationTraceLogbook.entries(of: trace, at: path, in: logbook) {
            DashboardTraceLogbookView(entries: entries, domain: trace.summary.domain, now: now)
        } else {
            Text(strings.traces.pathStepNotExecuted)
        }
    }
}

#Preview {
    ScrollView {
        if let trace = DashboardTracePreviewFixtures.trace(
            domain: .automation,
            itemId: "1700000000001",
            runId: DashboardTracePreviewFixtures.finishedRunId
        ).flatMap(AutomationTrace.init) {
            DashboardTraceStepDetailsView(
                trace: trace,
                path: "action/0",
                logbook: [],
                now: Date(),
                onOpenChild: { _ in }
            )
            .padding()
        }
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
