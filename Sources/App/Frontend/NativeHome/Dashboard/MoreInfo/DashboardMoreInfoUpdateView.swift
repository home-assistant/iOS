import HAKit
import Shared
import SwiftUI

/// The details of an update: the versions, what changed, and the buttons that install or skip it.
/// The app's side of the frontend's `more-info-update`.
struct DashboardMoreInfoUpdateView: View {
    @EnvironmentObject private var context: DashboardContext
    @State private var createsBackup = true

    let entity: HAEntity
    let now: Date

    /// The bits of `UpdateEntityFeature` the dialog depends on.
    private enum Feature {
        static let install = 1
        static let progress = 4
        static let backup = 8
    }

    var body: some View {
        let attributes = DashboardEntityAttributes(entity)
        let installed = attributes.string("installed_version")
        let latest = attributes.string("latest_version")
        let isAvailable = entity.state == "on"
        let call: (String, [String: HADashboardValue]) -> Void = { service, data in
            context.callService(domain: "update", service: service, entityId: entity.entityId, data: data)
        }
        HAMoreInfoUpdate(
            name: context.presenter.name(entityId: entity.entityId, entity: entity),
            icon: context.presenter.icon(entityId: entity.entityId, entity: entity),
            color: context.presenter.color(entity: entity),
            lastChanged: entity.lastChanged,
            now: now,
            state: context.presenter.stateText(entity),
            title: attributes.string("title"),
            versions: [
                installed.map {
                    HAMoreInfoUpdate.Version(label: L10n.NativeHome.MoreInfo.Update.installedVersion, value: $0)
                },
                latest.map {
                    HAMoreInfoUpdate.Version(label: L10n.NativeHome.MoreInfo.Update.latestVersion, value: $0)
                },
            ].compactMap { $0 },
            releaseURL: attributes.string("release_url").flatMap(URL.init(string:)),
            releaseNotes: attributes.string("release_summary"),
            isInstalling: attributes.bool("in_progress") == true,
            progress: attributes.supports(Feature.progress) ? attributes.number("update_percentage")
                .map { $0 / 100 } : nil,
            backup: attributes.supports(Feature.backup) ? HAMoreInfoUpdate.Backup(
                title: L10n.NativeHome.MoreInfo.Update.backup,
                isOn: $createsBackup
            ) : nil,
            isSkipped: latest != nil && attributes.string("skipped_version") == latest,
            canSkip: isAvailable && attributes.bool("auto_update") != true,
            canInstall: isAvailable && attributes.supports(Feature.install),
            onSkip: { call("skip", [:]) },
            onClearSkipped: { call("clear_skipped", [:]) },
            onInstall: attributes.supports(Feature.install) ? {
                call("install", attributes.supports(Feature.backup) ? ["backup": .bool(createsBackup)] : [:])
            } : nil
        )
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.entity("update.core", "on", [
        "friendly_name": "Home Assistant Core",
        "installed_version": "2026.12.1",
        "latest_version": "2026.12.2",
        "supported_features": 1 + 8,
    ]) {
        DashboardMoreInfoUpdateView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
