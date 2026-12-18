import SwiftUI

/// The `button` feature: a button that presses a button, activates a scene or runs a script, with
/// the variables the feature gives. The app's side of the frontend's `hui-button-card-feature`.
///
/// A script that asks for a value the feature does not give is opened in its details instead.
struct DashboardButtonFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    private let feature: HADashboardCardFeature

    init(feature: HADashboardCardFeature, entity: DashboardEntityObservable) {
        self.feature = feature
        self.entity = entity
    }

    var body: some View {
        if let state = entity.entity, ButtonFeature.supports(state), let domain = Domain(rawValue: state.domain) {
            HAControlButtonGroup(thickness: DashboardCardFeaturesView.height) {
                HAControlButton(
                    title: ButtonFeature.label(actionName: feature.actionName, strings: context.strings),
                    isDisabled: ButtonFeature.isDisabled(state)
                ) {
                    let entityId = state.entityId
                    let data = feature.data
                    Task { @MainActor in
                        if domain == .script,
                           await ButtonFeature.needsFields(
                               configuration: context.loadScriptConfiguration(entityId),
                               data: data
                           ) {
                            context.perform(.moreInfo(entityId: entityId))
                            return
                        }
                        context.callService(
                            domain: domain,
                            service: ButtonFeature.service(for: domain),
                            entityId: entityId,
                            data: ButtonFeature.data(data)
                        )
                    }
                }
            }
        }
    }
}

#Preview {
    DashboardButtonFeatureView(
        feature: HADashboardCardFeature(type: "button"),
        entity: DashboardEntityObservable(
            entityId: "button.doorbell",
            entity: DashboardPreviewFixtures.entity("button.doorbell", "unknown", ["friendly_name": "Doorbell"])
        )
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
