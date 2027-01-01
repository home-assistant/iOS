import SwiftUI

/// An update's skip and install buttons: the app's side of the frontend's
/// `hui-update-actions-card-feature`.
///
/// Install backs up first as the feature's `backup` says, for an update that can: always, never,
/// or after asking, as the frontend's `dialog-update-backup` does.
struct DashboardUpdateActionsFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    private let feature: HADashboardCardFeature
    @State private var asksForBackup = false

    init(feature: HADashboardCardFeature, entity: DashboardEntityObservable) {
        self.feature = feature
        self.entity = entity
    }

    var body: some View {
        if let state = entity.entity, UpdateActionsFeature.supports(state) {
            let install: (Bool) -> Void = { backup in
                context.callService(
                    domain: .update,
                    service: .install,
                    entityId: state.entityId,
                    data: UpdateActionsFeature.installData(backup: backup)
                )
            }
            HAControlButtonGroup(thickness: DashboardCardFeaturesView.height) {
                HAControlButton(
                    icon: .cancelIcon,
                    label: context.strings.updateSkip,
                    isDisabled: UpdateActionsFeature.isSkipDisabled(state),
                    size: nil
                ) {
                    context.callService(domain: .update, service: .skip, entityId: state.entityId)
                }
                HAControlButton(
                    icon: .cellphoneArrowDownIcon,
                    label: context.strings.updateInstall,
                    isDisabled: UpdateActionsFeature.isInstallDisabled(state),
                    size: nil
                ) {
                    switch UpdateActionsFeature.install(state, backup: feature.backup) {
                    case .ask: asksForBackup = true
                    case let .install(backup): install(backup)
                    }
                }
                .confirmationDialog(
                    context.strings.updateBackupTitle,
                    isPresented: $asksForBackup,
                    titleVisibility: .visible
                ) {
                    Button(context.strings.updateBackupCreate) { install(true) }
                    Button(context.strings.updateBackupNo) { install(false) }
                    Button(context.strings.cancel, role: .cancel) {}
                } message: {
                    Text(context.strings.updateBackupText)
                }
            }
        }
    }
}

#Preview {
    DashboardUpdateActionsFeatureView(
        feature: HADashboardCardFeature(type: "update-actions"),
        entity: DashboardEntityObservable(
            entityId: "update.core",
            entity: DashboardPreviewFixtures.entity("update.core", "on", [
                "friendly_name": "Home Assistant Core",
                "installed_version": "2026.12.1",
                "latest_version": "2026.12.2",
                "supported_features": 1 | 8,
            ])
        )
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
