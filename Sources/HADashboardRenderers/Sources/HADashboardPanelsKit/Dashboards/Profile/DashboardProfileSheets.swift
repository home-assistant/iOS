import HADashboardUIKit
import SwiftUI

/// The profile's sheets of the other slices, for the profile's own page, which only knows its
/// host as a ``DashboardPanelsHost``: a host that also answers a slice's requests
/// (``DashboardDashboardsHost``, ``DashboardRegistriesHost``) gets the native sheet, any other gets
/// `nil` and the page says the feature has no native version, as it did.
@MainActor
enum DashboardProfileSheets {
    /// Whether the host can customise the sidebar and set up multi-factor authentication.
    static func isAvailable(on host: any DashboardPanelsHost) -> Bool {
        host is any DashboardDashboardsHost
    }

    /// "Customize sidebar".
    static func sidebarEditor(on host: any DashboardPanelsHost) -> AnyView? {
        guard let host = host as? any DashboardDashboardsHost else {
            return nil
        }
        return sidebarEditor(host)
    }

    /// "Enable" on a multi-factor authentication module.
    static func mfaSetup(
        on host: any DashboardPanelsHost,
        moduleId: String,
        onFinish: @escaping (Bool) -> Void
    ) -> AnyView? {
        guard let host = host as? any DashboardDashboardsHost else {
            return nil
        }
        return mfaSetup(host, moduleId: moduleId, onFinish: onFinish)
    }

    /// Whether the host can change the user's own name and picture: one that uploads pictures.
    static func editsProfile(on host: any DashboardPanelsHost) -> Bool {
        host is any DashboardRegistriesHost
    }

    /// "Edit profile".
    static func profileEditor(
        on host: any DashboardPanelsHost,
        user: ProfileUser,
        onSave: @escaping () async -> Void
    ) -> AnyView? {
        guard let host = host as? any DashboardRegistriesHost else {
            return nil
        }
        return profileEditor(host, user: user, onSave: onSave)
    }

    private static func profileEditor(
        _ host: some DashboardRegistriesHost,
        user: ProfileUser,
        onSave: @escaping () async -> Void
    ) -> AnyView {
        AnyView(
            DashboardEditProfileSheet(host: host, user: user, onSave: onSave)
                .modifier(host.surroundings())
        )
    }

    private static func sidebarEditor(_ host: some DashboardDashboardsHost) -> AnyView {
        AnyView(DashboardSidebarEditorSheet(host: host).modifier(host.surroundings()))
    }

    private static func mfaSetup(
        _ host: some DashboardDashboardsHost,
        moduleId: String,
        onFinish: @escaping (Bool) -> Void
    ) -> AnyView {
        AnyView(
            DashboardMFASetupSheet(host: host, moduleId: moduleId, onFinish: onFinish)
                .modifier(host.surroundings())
        )
    }
}
