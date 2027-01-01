import HAKit
import SwiftUI

/// The details of an update: the versions, what changed, and the buttons that install or skip it.
/// The app's side of the frontend's `more-info-update`.
struct DashboardMoreInfoUpdateView: View {
    @EnvironmentObject private var context: DashboardContext
    @State private var createsBackup = true
    @State private var isExplainingAutoUpdate = false

    let entity: HAEntity
    let now: Date

    /// The bits of `UpdateEntityFeature` the dialog depends on.
    private enum Feature {
        static let install = 1
        static let specificVersion = 2
        static let progress = 4
        static let backup = 8
    }

    var body: some View {
        let attributes = DashboardEntityAttributes(entity)
        let installed = attributes.string("installed_version")
        let latest = attributes.string("latest_version")
        let isSkipped = latest != nil && attributes.string("skipped_version") == latest
        let isAvailable = entity.state == "on"
        let unknownVersion = context.presenter.stateName(
            Domain.State.unavailable.rawValue,
            domain: Domain.update.rawValue
        )
        let call: (Service, [String: HADashboardValue]) -> Void = { service, data in
            context.callService(domain: .update, service: service, entityId: entity.entityId, data: data)
        }
        HAMoreInfoUpdate(
            name: context.presenter.name(entityId: entity.entityId, entity: entity),
            icon: context.presenter.icon(entityId: entity.entityId, entity: entity),
            color: context.presenter.color(entity: entity),
            lastChanged: entity.lastChanged,
            now: now,
            state: context.presenter.stateText(entity),
            title: attributes.string("title"),
            // Both, always: a version the integration does not know is "Unavailable".
            versions: [
                HAMoreInfoUpdate.Version(
                    label: context.strings.updateInstalledVersion,
                    value: installed ?? unknownVersion
                ),
                HAMoreInfoUpdate.Version(label: context.strings.updateLatestVersion, value: latest ?? unknownVersion),
            ],
            releaseURL: attributes.string("release_url").flatMap(URL.init(string:)),
            releaseNotes: attributes.string("release_summary"),
            isInstalling: attributes.bool("in_progress") == true,
            // From 0 to 100, as `ha-progress-bar` takes it and the server sends it.
            progress: attributes.supports(Feature.progress) ? attributes.number("update_percentage") : nil,
            backup: attributes.supports(Feature.backup) ? HAMoreInfoUpdate.Backup(
                title: context.strings.updateBackup,
                isOn: $createsBackup
            ) : nil,
            isSkipped: isSkipped,
            // Not while installing; one that installs itself says why it cannot be skipped.
            canSkip: isAvailable && attributes.bool("in_progress") != true,
            // `updateButtonIsDisabled`: a version that was skipped can still be installed.
            canInstall: (isAvailable || isSkipped) && attributes.supports(Feature.install),
            onSkip: {
                if attributes.bool("auto_update") == true {
                    isExplainingAutoUpdate = true
                } else {
                    call(.skip, [:])
                }
            },
            onClearSkipped: { call(.clearSkipped, [:]) },
            onInstall: attributes.supports(Feature.install) ? {
                var data: [String: HADashboardValue] = [:]
                if attributes.supports(Feature.backup) {
                    data["backup"] = .bool(createsBackup)
                }
                // The version shown, for an integration that can install any.
                if attributes.supports(Feature.specificVersion), let latest {
                    data["version"] = .string(latest)
                }
                call(.install, data)
            } : nil
        )
        .alert(context.strings.updateAutoUpdateTitle, isPresented: $isExplainingAutoUpdate) {
            Button(context.strings.ok) {}
        } message: {
            Text(context.strings.updateAutoUpdateText)
        }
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
