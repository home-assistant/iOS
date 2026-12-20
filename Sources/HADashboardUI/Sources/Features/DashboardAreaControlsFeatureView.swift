import HAKit
import SwiftUI

/// A button for each kind of entity in an area (its lights, its fans, its blinds…) or for the
/// entities the feature names, each turning them all on or off together: the app's side of the
/// frontend's `hui-area-controls-card-feature`.
struct DashboardAreaControlsFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    /// The buttons read many entities, so they follow the store's revisions rather than any one
    /// of them.
    @State private var revision = 0
    private let feature: HADashboardCardFeature
    private let areaId: String
    private let excludedEntities: [String]?

    /// - Parameter excludedEntities: the entities the card leaves out of the area.
    init(feature: HADashboardCardFeature, areaId: String, excludedEntities: [String]?) {
        self.feature = feature
        self.areaId = areaId
        self.excludedEntities = excludedEntities
    }

    var body: some View {
        // Read, so that each new revision of the states draws the buttons again.
        let _ = revision
        let snapshot = context.states.snapshot
        let buttons = context.hass.area(areaId) == nil ? [] : AreaControls.buttons(
            controls: feature.areaControls,
            areaId: areaId,
            excluding: excludedEntities,
            hass: context.hass,
            state: { snapshot[$0] }
        )
        Group {
            if !buttons.isEmpty {
                HAControlButtonGroup(thickness: DashboardCardFeaturesView.height) {
                    ForEach(buttons, id: \.id) { button in
                        let entities = button.entityIds.compactMap { snapshot[$0] }
                        let first = entities.first
                        let domain = first.flatMap { Domain(rawValue: $0.domain) } ?? button.control?.domain ?? .light
                        // The kind's own icon for the state they are in together, or the entity's.
                        let icon = button.control.flatMap { control in
                            (try? HAEntity(
                                entityId: "\(control.domain.rawValue).area_controls",
                                state: button.state,
                                lastChanged: Date(),
                                lastUpdated: Date(),
                                attributes: control.deviceClass.map { ["device_class": $0.rawValue] } ?? [:],
                                context: .init(id: "", userId: nil, parentId: nil)
                            )).map(context.presenter.describer.icon)
                        } ?? context.presenter.icon(entityId: button.id, entity: first)
                        // The colour the kind has when it is on, whatever the button shows.
                        let color = DashboardEntityPresenter.color(DashboardEntityColor(
                            isActive: true,
                            themeVariables: EntityStateColor.properties(
                                domain: domain,
                                deviceClass: button.control?.deviceClass?.rawValue,
                                state: button.state,
                                isActive: true
                            ),
                            fallback: .icon
                        ))
                        HAControlButton(
                            icon: icon,
                            label: button.control.map { context.strings.areaControl($0, !button.isActive) }
                                ?? (
                                    button.isActive
                                        ? HADesignSystemEnvironment.current.strings.turnOff
                                        : HADesignSystemEnvironment.current.strings.turnOn
                                ),
                            size: nil,
                            tint: button.isActive ? color : nil
                        ) {
                            guard let toggle = GroupEntities.toggleService(for: entities) else {
                                return
                            }
                            context.perform(.performAction(HADashboardServiceCall(
                                domain: toggle.domain,
                                service: toggle.service,
                                target: ["entity_id": HADashboardValue(entities.map(\.entityId))]
                            )))
                        }
                        .accessibilityAddTraits(button.isActive ? .isSelected : [])
                    }
                }
            }
        }
        .onReceive(context.states.$revision) { revision = $0 }
    }
}

#Preview {
    DashboardAreaControlsFeatureView(
        feature: HADashboardCardFeature(type: "area-controls"),
        areaId: "living_room",
        excludedEntities: nil
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
