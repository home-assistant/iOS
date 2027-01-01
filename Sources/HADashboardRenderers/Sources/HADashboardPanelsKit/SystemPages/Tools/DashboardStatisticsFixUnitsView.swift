import HADashboardUIKit
import SwiftUI

/// A statistic whose unit changed to one its stored values cannot be converted to
/// (`dialog-statistics-fix-units-changed`), in a sheet's stack: what happened, and the choice
/// between saying the old values were in the new unit all along, without converting them, and
/// deleting them for good; Close and Fix issue at the bottom.
struct DashboardStatisticsFixUnitsView<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    @State private var action: StatisticsUnitsFix? = .update
    @State private var isFixing = false
    @State private var failure: String?
    private let issue: StatisticIssue
    private let name: String
    private let onFixed: () -> Void

    init(host: Host, issue: StatisticIssue, name: String, onFixed: @escaping () -> Void) {
        self.host = host
        self.issue = issue
        self.name = name
        self.onFixed = onFixed
    }

    private var strings: SystemPagesToolsStrings {
        pagesStrings.tools
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                Text(strings.statisticsFixUnitsText1(
                    name,
                    issue.statisticId,
                    issue.stateUnit ?? "",
                    issue.metadataUnit ?? ""
                ))
                Text(strings.statisticsFixUnitsText2)
                Text(strings.statisticsFixUnitsText3)
                HARadioGroup(
                    label: strings.statisticsFixUnitsHowTo,
                    options: [
                        HAChoiceOption(
                            id: StatisticsUnitsFix.update,
                            label: strings.statisticsFixUnitsUpdate(issue.metadataUnit ?? "", issue.stateUnit ?? "")
                        ),
                        HAChoiceOption(id: StatisticsUnitsFix.clear, label: strings.statisticsFixUnitsClear),
                    ],
                    selection: $action,
                    isDisabled: isFixing
                )
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .dashboardBottomButtons {
            HStack(spacing: DesignSystem.Spaces.two) {
                Button {
                    dismiss()
                } label: {
                    Text(panelStrings.closeLabel)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.secondaryButton)
                Button {
                    Task {
                        await fix()
                    }
                } label: {
                    HStack {
                        if isFixing {
                            ProgressView()
                        }
                        Text(strings.statisticsFix)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.primaryButton)
                .disabled(isFixing || action == nil)
            }
        }
        .navigationTitle(strings.statisticsFixUnitsTitle)
        .navigationBarTitleDisplayMode(.inline)
        .interactiveDismissDisabled(isFixing)
        .systemPagesFailureAlert($failure)
    }

    /// `recorder/update_statistics_metadata` with the entity's unit, or
    /// `recorder/clear_statistics`; then the list is read again and the sheet left.
    private func fix() async {
        guard let action else {
            return
        }
        isFixing = true
        let result = await host.systemPages(action.request(for: issue))
        isFixing = false
        switch result {
        case .success:
            onFixed()
            dismiss()
        case let .failure(error):
            failure = error.message ?? panelStrings.errorLabel
        }
    }
}

#Preview {
    NavigationStack {
        DashboardStatisticsFixUnitsView(
            host: DashboardSystemPagesPreviewHost(),
            issue: StatisticIssue(
                type: .unitsChanged,
                statisticId: "sensor.water_meter",
                stateUnit: "L",
                stateUnitClass: "volume",
                metadataUnit: "kWh"
            ),
            name: "Water meter",
            onFixed: {}
        )
    }
}
