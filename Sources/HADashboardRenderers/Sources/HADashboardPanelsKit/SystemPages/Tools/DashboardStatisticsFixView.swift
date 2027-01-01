import HADashboardUIKit
import SwiftUI

/// What is wrong with a statistic and what can be done about it (`dialog-statistics-fix`), in a
/// sheet's stack: the issue explained as the frontend explains it, with its links, and at the
/// bottom Close and Delete, which deletes the statistic's long-term statistics for good, or only
/// OK for an issue nothing can be done about here.
struct DashboardStatisticsFixView<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @ObservedObject private var host: Host
    @State private var isClearing = false
    @State private var failure: Failure?
    private let issue: StatisticIssue
    private let name: String
    private let onFixed: () -> Void

    private struct Failure: Identifiable {
        let id = UUID()
        let title: String
        let text: String
    }

    static var recorderDocumentation: String {
        "https://www.home-assistant.io/integrations/recorder/#configure-filter"
    }

    static var stateClassDocumentation: String {
        "https://contributors.home-assistant.io/core/entities/sensor/#long-term-statistics"
    }

    /// - Parameter onFixed: Called once the statistics were deleted, or deleting them failed.
    init(host: Host, issue: StatisticIssue, name: String, onFixed: @escaping () -> Void) {
        self.host = host
        self.issue = issue
        self.name = name
        self.onFixed = onFixed
    }

    private var strings: SystemPagesToolsStrings {
        pagesStrings.tools
    }

    /// Whether the dialog offers to delete: every issue but an entity that is not recorded, and
    /// one this version does not know.
    private var canDelete: Bool {
        issue.type != .entityNotRecorded && issue.type != .unknown
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                content
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .dashboardBottomButtons {
            HStack(spacing: DesignSystem.Spaces.two) {
                if canDelete {
                    Button {
                        dismiss()
                    } label: {
                        Text(panelStrings.closeLabel)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.secondaryButton)
                    Button {
                        Task {
                            await clear()
                        }
                    } label: {
                        HStack {
                            if isClearing {
                                ProgressView()
                            }
                            Text(strings.delete)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.negativeButton)
                    .disabled(isClearing)
                } else {
                    Button {
                        dismiss()
                    } label: {
                        Text(panelStrings.okLabel)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.primaryButton)
                }
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .interactiveDismissDisabled(isClearing)
        .alert(failure?.title ?? "", isPresented: Binding(get: { failure != nil }, set: { isShown in
            if !isShown {
                failure = nil
                onFixed()
                dismiss()
            }
        }), presenting: failure) { _ in
            Button(panelStrings.okLabel, role: .cancel) {}
        } message: { failure in
            Text(failure.text)
        }
    }

    private var title: String {
        switch issue.type {
        case .noState: strings.statisticsFixNoStateTitle
        case .entityNotRecorded: strings.statisticsFixNotRecordedTitle
        case .entityNoLongerRecorded: strings.statisticsFixNoLongerRecordedTitle
        case .stateClassRemoved: strings.statisticsFixStateClassTitle
        case .unitsChanged: strings.statisticsFixUnitsTitle
        case .meanTypeChanged: strings.statisticsFixMeanTypeTitle
        case .unknown: strings.statisticsFixNoSupportTitle
        }
    }

    @ViewBuilder private var content: some View {
        let id = issue.statisticId
        switch issue.type {
        case .noState:
            Text(strings.statisticsFixNoStateText1(name, id))
            Text(strings.statisticsFixDeleteQuestion(id))
        case .entityNotRecorded:
            Text(strings.statisticsFixNotRecordedText1(name, id))
            Text(strings.statisticsFixExcludedText)
            link(strings.statisticsFixRecorderLink, to: Self.recorderDocumentation)
        case .entityNoLongerRecorded:
            Text(strings.statisticsFixNoLongerRecordedText1(name, id))
            Text(strings.statisticsFixExcludedText)
            link(strings.statisticsFixRecorderLink, to: Self.recorderDocumentation)
            Text(strings.statisticsFixNoLongerRecordedText4)
        case .stateClassRemoved:
            Text(strings.statisticsFixStateClassText1(name, id))
            Text(strings.statisticsFixStateClassText2)
            bullet {
                Text(strings.statisticsFixStateClassText3)
            }
            bullet {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                    Text(strings.statisticsFixStateClassText4)
                    link(strings.statisticsFixStateClassLink, to: Self.stateClassDocumentation)
                }
            }
            bullet {
                Text(strings.statisticsFixStateClassText5)
            }
            Text(strings.statisticsFixDeleteQuestion(id))
        case .meanTypeChanged:
            Text(strings.statisticsFixMeanTypeText1(
                name,
                id,
                strings.meanType(issue.metadataMeanType),
                strings.meanType(issue.stateMeanType)
            ))
            Text(strings.statisticsFixMeanTypeText2)
            Text(strings.statisticsFixDeleteQuestion(id))
        case .unitsChanged, .unknown:
            Text(strings.statisticsFixNoSupportText)
        }
    }

    private func bullet(@ViewBuilder _ content: () -> some View) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: DesignSystem.Spaces.one) {
            Text("•")
            content()
        }
    }

    private func link(_ title: String, to address: String) -> some View {
        Button {
            if let url = URL(string: address) {
                openURL(url)
            }
        } label: {
            Text(title)
                .multilineTextAlignment(.leading)
        }
        .buttonStyle(.linkButton)
    }

    /// `recorder/clear_statistics` with the statistic. A failure is said (a timeout as not done
    /// yet); either way the list is read again, as the frontend's `fixedCallback` has it.
    private func clear() async {
        isClearing = true
        let result = await host.systemPages(.clearStatistics(statisticIds: [issue.statisticId], range: nil))
        isClearing = false
        switch result {
        case .success:
            onFixed()
            dismiss()
        case let .failure(error):
            failure = error.code == "timeout"
                ? Failure(title: strings.statisticsClearingTimeoutTitle, text: strings.statisticsClearingTimeoutText)
                : Failure(title: strings.statisticsClearingFailed, text: error.message ?? "")
        }
    }
}

#Preview {
    NavigationStack {
        DashboardStatisticsFixView(
            host: DashboardSystemPagesPreviewHost(),
            issue: StatisticIssue(type: .stateClassRemoved, statisticId: "sensor.old_meter"),
            name: "Old meter",
            onFixed: {}
        )
    }
}
