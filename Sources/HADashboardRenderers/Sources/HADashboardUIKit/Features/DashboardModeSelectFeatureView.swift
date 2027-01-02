import HAKit
import SwiftUI

/// A feature that picks one of an entity's modes, from a menu or a row of icons: the app's side
/// of the frontend's `HuiModeSelectCardFeatureBase` and the features built on it (a fan's
/// presets, a thermostat's modes, a select's options, a player's sources…).
///
/// The mode picked shows at once and goes back if the server says no.
struct DashboardModeSelectFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    private let feature: HADashboardCardFeature
    private let mode: ModeSelectFeature
    /// The mode picked and not yet confirmed by the entity.
    @State private var pending: String?

    init(feature: HADashboardCardFeature, mode: ModeSelectFeature, entity: DashboardEntityObservable) {
        self.feature = feature
        self.mode = mode
        self.entity = entity
    }

    var body: some View {
        if let state = entity.entity, mode.supports(state) {
            control(state)
                .onChange(of: mode.value(of: state)) { _ in
                    pending = nil
                }
                .dashboardPendingChoice($pending)
        }
    }

    private func control(_ state: HAEntity) -> some View {
        let presenter = context.presenter
        let isDisabled = state.state == Domain.State.unavailable.rawValue
        let label = mode.valueIsState && mode.domain != .select
            ? context.strings.mode
            : presenter.attributeName(mode.attribute, of: state)
        let selection = Binding<String?>(
            get: { pending ?? mode.value(of: state) },
            set: { value in
                guard let value, value != pending ?? mode.value(of: state) else {
                    return
                }
                pending = value
                context.callService(
                    domain: mode.actionDomain(for: state),
                    service: mode.service,
                    entityId: state.entityId,
                    data: mode.data(for: value)
                )
            }
        )
        let modes = mode.modes(of: state, chosen: feature.choices)
        return Group {
            if mode.drawsIcons(style: feature.style) {
                HAControlSelect(
                    options: modes.map { value in
                        HAControlSelectOption(id: value, label: text(value, of: state), icon: icon(value, of: state))
                    },
                    selection: selection,
                    hidesOptionLabels: true,
                    isDisabled: isDisabled,
                    tint: context.presenter.color(entity: state),
                    thickness: DashboardCardFeaturesView.height,
                    padding: .zero
                )
            } else {
                HAControlSelectMenu(
                    label: label,
                    icon: mode.menuIcon,
                    options: modes.map { value in
                        HAControlSelectOption(
                            id: value,
                            label: text(value, of: state),
                            // A thermostat's menu names its modes without their icons, as the
                            // frontend's does.
                            icon: mode.domain == .climate && mode.valueIsState ? nil : icon(value, of: state)
                        )
                    },
                    selection: selection,
                    hidesLabel: !mode.showsLabel,
                    showsArrow: true,
                    isDisabled: isDisabled
                )
                .frame(height: DashboardCardFeaturesView.height)
            }
        }
    }

    private func text(_ value: String, of state: HAEntity) -> String {
        mode.valueIsState
            ? context.presenter.stateName(value, of: state)
            : context.presenter.attributeText(mode.attribute, of: state, value: value)
    }

    private func icon(_ value: String, of state: HAEntity) -> MaterialDesignIcons? {
        if mode.domain == .climate, mode.valueIsState {
            return ClimateHvacMode.icon(forMode: value)
        }
        return context.presenter.attributeIcon(mode.attribute, value: value, of: state) ?? mode.defaultIcon(for: value)
    }
}

#Preview {
    VStack {
        if let mode = ModeSelectFeature(kind: .climateHvacModes) {
            DashboardModeSelectFeatureView(
                feature: HADashboardCardFeature(type: "climate-hvac-modes"),
                mode: mode,
                entity: DashboardPreviewFixtures.context.states.observable(for: "climate.living_room")
            )
        }
        if let mode = ModeSelectFeature(kind: .fanPresetModes) {
            DashboardModeSelectFeatureView(
                feature: HADashboardCardFeature(type: "fan-preset-modes"),
                mode: mode,
                entity: DashboardPreviewFixtures.context.states.observable(for: "fan.living_room")
            )
        }
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
