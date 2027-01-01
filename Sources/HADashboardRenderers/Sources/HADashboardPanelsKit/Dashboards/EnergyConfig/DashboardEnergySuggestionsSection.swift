import HADashboardUIKit
import SwiftUI

/// The meters that are not in the energy dashboard yet, as a section of the energy configuration's
/// list (`ha-energy-suggestions`): each can be added as what it measures or dismissed, and a
/// dismissed one, while those are shown, restored. Nothing when there is nothing to suggest.
struct DashboardEnergySuggestionsSection<Host: DashboardDashboardsHost>: View {
    @Environment(\.dashboardsStrings) private var allStrings
    @ObservedObject var model: DashboardEnergyConfigModel<Host>
    let tab: EnergyConfigTab
    let offered: [EnergyMeterSuggestion]
    /// The dismissed ones, when they are shown.
    let dismissed: [EnergyMeterSuggestion]
    @Binding var notice: DashboardsNotice?
    /// Opens the editor of a new item with the meter filled in.
    let onAdd: (EnergyConfigDraft) -> Void

    @State private var showsAll = false

    /// From this many on, only the first few are shown until the rest is asked for.
    private static var collapsedFrom: Int { 6 }
    private static var collapsedCount: Int { 3 }

    private var strings: DashboardsEnergyStrings {
        allStrings.energy
    }

    private var isCollapsed: Bool {
        !showsAll && offered.count >= Self.collapsedFrom
    }

    var body: some View {
        if model.hasFailedSuggestions {
            Section {
                HAAlertView(alertType: .error, narrow: true) {
                    Text(strings.text("suggestions.load_failed"))
                } action: {
                    Button(strings.retry) {
                        Task {
                            await model.loadSuggestions()
                        }
                    }
                    .buttonStyle(.haCompact(appearance: .plain))
                }
                .listRowInsets(EdgeInsets())
            }
        } else if !offered.isEmpty || !dismissed.isEmpty {
            Section {
                rows
            } header: {
                Text(
                    offered.isEmpty
                        ? strings.text("suggestions.dismissed_title")
                        : strings.suggestionsTitle(offered.count)
                )
            } footer: {
                Text(strings.text(offered.isEmpty ? "suggestions.dismissed_sub" : "suggestions.sub"))
            }
            .onChange(of: tab) { _ in
                showsAll = false
            }
        }
    }

    @ViewBuilder private var rows: some View {
        ForEach(isCollapsed ? Array(offered.prefix(Self.collapsedCount)) : offered) { suggestion in
            row(suggestion, action: "suggestions.dismiss") {
                await model.dismiss([suggestion.id])
            }
        }
        if isCollapsed {
            Button(strings.text(
                "suggestions.show_more",
                ["count": String(offered.count - Self.collapsedCount)]
            )) {
                withAnimation {
                    showsAll = true
                }
            }
        }
        if offered.count > Self.collapsedCount {
            Button(strings.text("suggestions.dismiss_all")) {
                Task {
                    await say(model.dismiss(offered.map(\.id)), failure: "suggestions.dismiss_all_failed")
                }
            }
        }
        if !offered.isEmpty, !dismissed.isEmpty {
            Text(strings.text("suggestions.dismissed"))
                .haFont(.subheadline.weight(.medium))
                .haTextStyle(.secondary)
                .accessibilityAddTraits(.isHeader)
        }
        ForEach(dismissed) { suggestion in
            row(suggestion, action: "suggestions.restore") {
                await model.restore(suggestion.id)
            }
        }
    }

    private func row(
        _ suggestion: EnergyMeterSuggestion,
        action: String,
        perform: @escaping () async -> DashboardPanelError?
    ) -> some View {
        DashboardEnergySuggestionRow(
            suggestion: suggestion,
            name: model.label(ofStatistic: suggestion.statisticId),
            area: model.areaName(ofStatistic: suggestion.statisticId),
            actionTitle: strings.text(action),
            onOpen: {
                model.host.context.run(.moreInfo(entityId: suggestion.statisticId))
            },
            onAdd: { slot in
                onAdd(EnergyConfigDraft(adding: suggestion.statisticId, as: slot))
            },
            onAction: {
                await say(perform(), failure: "\(action)_failed")
            }
        )
    }

    private func say(_ error: DashboardPanelError?, failure: String) {
        if let error {
            notice = DashboardsNotice(
                title: strings.text(failure),
                text: error.message ?? allStrings.common.unknownError
            )
        }
    }
}

#Preview {
    NavigationStack {
        DashboardEnergyConfigPage(host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context))
    }
}
