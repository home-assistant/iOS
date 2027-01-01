import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI
import Testing

/// What a row of the helpers list pushes is decided here: the helper's own form, where it is
/// changed and deleted, or the entity's settings.
@MainActor
struct RegistriesHelperLinkTests {
    private let toggle = HelpersTableRow(
        entityId: "input_boolean.agent_toggle",
        name: "Agent toggle",
        type: "input_boolean",
        isEditable: true
    )

    /// The page as the helpers list asks for it: with its generic host, whatever it is.
    private func page(_ host: some DashboardPanelsHost, _ row: HelpersTableRow) -> AnyView? {
        RegistriesHelperLink.page(host: host, row: row)
    }

    @Test func aFormHelperMadeInTheInterfaceOpensItsForm() {
        #expect(RegistriesHelperLink.formDomain(of: toggle) == .inputBoolean)
        for domain in HelperDomain.allCases {
            let row = HelpersTableRow(
                entityId: "\(domain.rawValue).a",
                name: "A",
                type: domain.rawValue,
                isEditable: true
            )
            #expect(RegistriesHelperLink.formDomain(of: row) == domain)
        }
    }

    @Test func aHelperOfYAMLOrOfAnIntegrationsEntryOpensTheEntitySettings() {
        let yaml = HelpersTableRow(entityId: "timer.yaml", name: "Timer", type: "timer", isEditable: false)
        let template = HelpersTableRow(entityId: "sensor.comfort", name: "Comfort", type: "template", isEditable: true)
        #expect(RegistriesHelperLink.formDomain(of: yaml) == nil)
        #expect(RegistriesHelperLink.formDomain(of: template) == nil)
        let host = DashboardRegistriesPreviewHost()
        #expect(page(host, yaml) == nil)
        #expect(page(host, template) == nil)
        // An entry without an entity has no settings of one either.
        let broken = HelpersTableRow(entry: ConfigEntry(entryId: "a", domain: "timer", title: "A", state: .setupError))
        #expect(page(host, broken) == nil)
    }

    @Test func theFormIsPushedOnAHostThatCanChangeTheRegistries() {
        #expect(page(DashboardRegistriesPreviewHost(), toggle) != nil)
    }

    @Test func aHostThatCannotChangeTheRegistriesKeepsTheEntitySettings() {
        #expect(page(DashboardPanelsPreviewHost(), toggle) == nil)
    }
}
