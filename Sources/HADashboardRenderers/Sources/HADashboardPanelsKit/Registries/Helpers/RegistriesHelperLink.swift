import HADashboardUIKit
import SwiftUI

/// Where a row of the helpers list leads for a helper the frontend edits with a form of its own
/// (toggle, button, date and time, number, dropdown, text, counter, timer, schedule): its form,
/// where it is changed and deleted. Any other helper, or a host that cannot change the
/// registries, has none, and the row leads where it always did.
@MainActor
enum RegistriesHelperLink {
    /// The kind of form a row of the helpers list opens, `nil` for a row that opens the entity's
    /// settings: a helper of one of the helper domains (the row's type, as the helpers table has
    /// it) that was made in the interface. One of YAML cannot be changed, and a helper an
    /// integration's entry makes is changed through that entry's options.
    static func formDomain(of row: HelpersTableRow) -> HelperDomain? {
        row.isEditable ? HelperDomain(rawValue: row.type) : nil
    }

    /// The page a row of the helpers list pushes instead of the entity's settings, `nil` when it
    /// pushes those: the helper's form (``formDomain(of:)``), on a host that can change the
    /// registries.
    static func page(host: any DashboardPanelsHost, row: HelpersTableRow) -> AnyView? {
        guard let domain = formDomain(of: row), let entityId = row.entityId,
              let host = host as? any DashboardRegistriesHost else {
            return nil
        }
        return form(host: host, domain: domain, entityId: entityId)
    }

    /// "Create helper" with the forms of the helpers the frontend creates itself, for a host that
    /// can change the registries.
    static func addPage(host: any DashboardPanelsHost, onFinish: @escaping () -> Void) -> AnyView? {
        guard let host = host as? any DashboardRegistriesHost else {
            return nil
        }
        return addPage(registries: host, onFinish: onFinish)
    }

    private static func addPage(
        registries host: some DashboardRegistriesHost,
        onFinish: @escaping () -> Void
    ) -> AnyView {
        AnyView(
            RegistriesHelpersAddPage(host: host, domain: nil, onFinish: onFinish)
                .environment(\.registriesIsPushed, false)
        )
    }

    private static func form(host: some DashboardRegistriesHost, domain: HelperDomain, entityId: String) -> AnyView {
        AnyView(
            RegistriesHelperFormPage(host: host, domain: domain, entityId: entityId)
                .environment(\.registriesIsPushed, true)
        )
    }
}
