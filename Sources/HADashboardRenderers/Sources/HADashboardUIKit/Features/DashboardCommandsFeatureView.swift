import HAKit
import SwiftUI

/// A feature that is a row of commands on the entity's own domain (a vacuum's, a mower's, a
/// counter's), drawn as the frontend's `ha-control-button-group`.
struct DashboardCommandsFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    private let domain: Domain
    private let buttons: (HAEntity, DashboardStrings) -> [FeatureCommandButton]

    /// - Parameter buttons: the row for the entity as it is now; drawn only for an entity of `domain`.
    init(
        entity: DashboardEntityObservable,
        domain: Domain,
        buttons: @escaping (HAEntity, DashboardStrings) -> [FeatureCommandButton]
    ) {
        self.entity = entity
        self.domain = domain
        self.buttons = buttons
    }

    var body: some View {
        if let state = entity.entity, state.domain == domain.rawValue {
            let row = buttons(state, context.strings)
            if !row.isEmpty {
                HAControlButtonGroup(thickness: DashboardCardFeaturesView.height) {
                    ForEach(row, id: \.id) { button in
                        HAControlButton(
                            icon: button.icon,
                            label: button.label,
                            isDisabled: button.isDisabled,
                            size: nil
                        ) {
                            context.callService(domain: domain, service: button.service, entityId: state.entityId)
                        }
                    }
                }
            }
        }
    }
}

#Preview {
    DashboardCommandsFeatureView(
        entity: DashboardPreviewFixtures.context.states.observable(for: "vacuum.downstairs"),
        domain: .vacuum
    ) { entity, strings in
        FeatureCommands.vacuum(entity, commands: nil, strings: strings)
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
