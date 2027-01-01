import HADashboardUIKit
import SwiftUI

/// The energy dashboard's set-up, shown while nothing is configured (`energy-setup-wizard-card`):
/// one card of the energy configuration a step (the grid, solar panels, the battery, gas, water,
/// the devices), with the step it is on, a way back and forth, and at the end the button that
/// shows the dashboard, which asks for at least one statistic first.
public struct DashboardEnergySetupWizard<Host: DashboardDashboardsHost>: View {
    @Environment(\.dashboardsStrings) private var allStrings
    @StateObject private var model: DashboardEnergyConfigModel<Host>
    @State private var step = 0
    @State private var removing: EnergyConfigItem?
    @State private var notice: DashboardsNotice?
    private let onDone: () -> Void

    /// The steps, in the frontend's order.
    static var steps: [EnergyConfigGroup] {
        [
            EnergyConfigGroup(tab: .electricity, kind: .grid),
            EnergyConfigGroup(tab: .electricity, kind: .solar),
            EnergyConfigGroup(tab: .electricity, kind: .battery),
            EnergyConfigGroup(tab: .gas, kind: .gas),
            EnergyConfigGroup(tab: .water, kind: .water),
            EnergyConfigGroup(tab: .electricity, kind: .device),
        ]
    }

    /// - Parameter onDone: something is set up, and the dashboard can be drawn.
    public init(host: Host, onDone: @escaping () -> Void) {
        _model = StateObject(wrappedValue: DashboardEnergyConfigModel(host: host))
        self.onDone = onDone
    }

    private var strings: DashboardsEnergyStrings {
        allStrings.energy
    }

    public var body: some View {
        Group {
            if let document = model.document {
                let group = Self.steps[min(step, Self.steps.count - 1)]
                HAInsetList {
                    Section {
                        Text(strings.setupStep(step + 1, Self.steps.count))
                            .haFont(.footnote)
                            .haTextStyle(.secondary)
                    }
                    .listRowBackground(Color.clear)
                    DashboardEnergyConfigCard(
                        model: model,
                        group: group,
                        items: document.items(in: group),
                        removing: $removing,
                        notice: $notice
                    )
                }
                .dashboardBottomButtons {
                    buttons(document)
                }
            } else if let failure = model.failure {
                DashboardSystemLoadingView(failure: .some(failure))
            } else {
                DashboardSystemLoadingView(failure: nil)
            }
        }
        .navigationTitle(strings.text("caption"))
        .navigationBarTitleDisplayMode(.inline)
        .modifier(DashboardsNoticeAlert(notice: $notice))
        .task {
            await model.load()
        }
    }

    private func buttons(_ document: EnergyConfigDocument) -> some View {
        HStack(spacing: DesignSystem.Spaces.one) {
            if step > 0 {
                Button(strings.setupBack) {
                    step -= 1
                }
                .buttonStyle(.secondaryButton)
            }
            Button {
                if step < Self.steps.count - 1 {
                    step += 1
                } else if document.isEmpty {
                    notice = DashboardsNotice(
                        title: strings.setupNothingSelectedTitle,
                        text: strings.setupNothingSelectedDescription
                    )
                } else {
                    onDone()
                }
            } label: {
                Text(step < Self.steps.count - 1 ? strings.setupNext : strings.setupDone)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.primaryButton)
        }
    }
}

#Preview {
    NavigationStack {
        DashboardEnergySetupWizard(host: DashboardPanelsPreviewHost()) {}
    }
}
