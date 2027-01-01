import HADashboardUIKit
import SwiftUI

/// How a data entry flow ended, at the head of its last page: the icon of the integration it was for, with
/// whether it worked, and what happened.
struct DataEntryFlowOutcome: View {
    private enum Constants {
        static let iconSize: CGFloat = 60
        static let iconCornerRadius: CGFloat = 12
    }

    @Environment(\.dashboardPanelStrings) private var strings
    let step: DataEntryFlowStep
    let type: DataEntryFlowType
    let words: DataEntryFlowWords

    private var hasStopped: Bool { step.type == .abort }

    var body: some View {
        HAOutcomeHeader(heading, outcome: hasStopped ? .stopped : .success) {
            DashboardIntegrationIcon(
                domain: step.result?["domain"]?.stringValue ?? words.domain(of: step),
                size: Constants.iconSize,
                fallback: .puzzleOutlineIcon
            )
            // Some are a square of their own colour.
            .clipShape(RoundedRectangle(cornerRadius: Constants.iconCornerRadius, style: .continuous))
        } detail: {
            if let detail {
                HAMarkdownText(detail)
            }
        }
    }

    /// What happened, as the frontend says it.
    private var heading: String {
        let flow = strings.flow
        if hasStopped {
            return flow.aborted
        }
        switch type {
        case .optionsFlow: return flow.optionsSaved
        case .repairFlow: return flow.repaired
        default: return made
        }
    }

    /// What the integration says about it, or else what the heading leaves out.
    private var detail: String? {
        let flow = strings.flow
        if hasStopped {
            return words.abortReason(of: step) ?? step.reason ?? flow.failed
        }
        if let description = words.createEntryDescription(of: step) {
            return description
        }
        switch type {
        case .optionsFlow, .repairFlow: return integrationName
        default: return String(format: flow.createdConfig, made)
        }
    }

    private var integrationName: String? {
        words.integrationTitle(words.domain(of: step))
    }

    /// What the flow made, as the server calls it.
    private var made: String {
        step.title.flatMap { $0.isEmpty ? nil : $0 } ?? integrationName ?? words.domain(of: step)
    }
}

#Preview {
    let start = DataEntryFlowStart.config(handler: "sun")
    return Group {
        if let step = DataEntryFlowStep(DashboardFlowPreviewFixtures.step(for: "sun")) {
            DataEntryFlowOutcome(
                step: step,
                type: start.type,
                words: DataEntryFlowWords(start: start, translations: DashboardFlowPreviewFixtures.translations)
            )
        }
    }
}
