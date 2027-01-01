import HADashboardUIKit
import SwiftUI

/// Which cards the energy dashboard shows, for everyone (`dialog-energy-customise`): a switch per
/// card, a section per view. A card whose source or device is not configured is not shown whatever
/// its switch says, so that one is off and cannot be changed.
struct DashboardEnergyCustomizeSheet<Host: DashboardDashboardsHost>: View {
    @Environment(\.dashboardsStrings) private var allStrings
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var host: Host
    let preferences: EnergyDashboardPreferences
    /// Says the cards were saved.
    let onSaved: () -> Void

    /// The cards hidden on the server; `nil` until they are read.
    @State private var saved: EnergyHiddenCards?
    @State private var hidden = EnergyHiddenCards()
    @State private var loadError: String?
    @State private var saveError: String?
    @State private var isSaving = false

    private var strings: DashboardsEnergyStrings {
        allStrings.energy
    }

    private var isDirty: Bool {
        saved.map { !hidden.isSame(as: $0) } ?? false
    }

    var body: some View {
        NavigationStack {
            content
                .navigationTitle(strings.text("customise.title"))
                .navigationBarTitleDisplayMode(.inline)
                .interactiveDismissDisabled(isDirty || isSaving)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button(allStrings.common.cancel) {
                            dismiss()
                        }
                        .disabled(isSaving)
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        if isSaving {
                            ProgressView()
                        } else {
                            Button(allStrings.common.save) {
                                Task {
                                    await save()
                                }
                            }
                            .disabled(!isDirty)
                        }
                    }
                }
        }
        .task {
            await load()
        }
    }

    @ViewBuilder private var content: some View {
        if saved != nil {
            HAInsetList {
                if let saveError {
                    Section {
                        HAAlertView(
                            saveError,
                            title: strings.text("customise.save_failed"),
                            alertType: .error
                        )
                        .listRowInsets(EdgeInsets())
                    }
                }
                ForEach(EnergyHiddenCards.groups(for: preferences), id: \.view) { group in
                    Section(title(of: group.view)) {
                        ForEach(group.cards, id: \.self, content: row)
                    }
                }
            }
            .disabled(isSaving)
        } else if let loadError {
            DashboardSystemLoadingView(failure: .some(loadError))
        } else {
            DashboardSystemLoadingView(failure: nil)
        }
    }

    private func row(_ card: EnergyCardKey) -> some View {
        let isApplicable = card.isApplicable(to: preferences)
        return Toggle(isOn: Binding(
            get: { isApplicable && !hidden.hides(card) },
            set: { isShown in
                saveError = nil
                hidden.set(card, isHidden: !isShown)
            }
        )) {
            VStack(alignment: .leading, spacing: 2) {
                Text(card.title.text(panelStrings))
                    .haTextStyle(isApplicable ? .primary : .secondary)
                if !isApplicable {
                    Text(strings.text("customise.unavailable"))
                        .haFont(.footnote)
                        .haTextStyle(.secondary)
                }
            }
        }
        .disabled(!isApplicable)
    }

    private func title(of view: EnergyViewPath) -> String {
        switch view {
        case .overview, .now: strings.text("customise.groups.\(view.rawValue)")
        case .electricity, .gas, .water, .setup: strings.text("tabs.\(view.rawValue)")
        }
    }

    private func load() async {
        guard saved == nil else {
            return
        }
        switch await host.dashboards(.systemData(.energy)) {
        case let .success(answer):
            hidden = EnergyHiddenCards(systemData: answer["value"])
            saved = hidden
        case let .failure(error):
            loadError = error.message ?? allStrings.common.unknownError
        }
    }

    private func save() async {
        isSaving = true
        defer { isSaving = false }
        switch await host.dashboards(.saveSystemData(.energy, hidden.systemData)) {
        case .success:
            onSaved()
            dismiss()
        case let .failure(error):
            saveError = error.message ?? allStrings.common.unknownError
        }
    }
}

#Preview {
    let host = DashboardPanelsPreviewHost()
    return DashboardEnergyCustomizeSheet(
        host: host,
        preferences: EnergyDashboardPreferences(value: .object(DashboardsPreviewFixtures.energyPreferences)),
        onSaved: {}
    )
    .environmentObject(host.context)
}
