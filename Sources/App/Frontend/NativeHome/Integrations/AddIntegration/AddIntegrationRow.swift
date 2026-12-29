import HADashboardPanelsKit
import Shared
import SwiftUI

/// What a row of "Add integration" shows: an integration's or a brand's icon, its name, and what
/// the frontend says under it (`ha-integration-list-item`).
struct AddIntegrationRow: View {
    let domain: String
    let title: String
    var details: [String] = []
    let accessory: AddIntegrationRowAccessory

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            DashboardIntegrationIcon(domain: domain)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                if !details.isEmpty {
                    Text(details.joined(separator: " • "))
                        .haFont(.subheadline)
                        .haTextStyle(.secondary)
                        .lineLimit(2)
                }
            }
            Spacer(minLength: .zero)
            switch accessory {
            case .page:
                Image(systemSymbol: .chevronForward)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            case let .count(count):
                Text(count, format: .number)
                    .haTextStyle(.secondary)
                Image(systemSymbol: .chevronForward)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            case .add:
                EmptyView()
            }
        }
        .accessibilityElement(children: .combine)
    }
}

extension AddIntegrationRow {
    /// The row of an integration or a brand.
    ///
    /// - Parameter listsIntegrations: whether a brand names what it groups, as a search's does.
    init(
        _ integration: IntegrationDescription,
        leadsToPage: Bool,
        isDiscovered: Bool = false,
        listsIntegrations: Bool = false
    ) {
        var details: [String] = []
        if isDiscovered {
            details.append(FrontendStrings.uiPanelConfigIntegrationsDiscovered)
        }
        if listsIntegrations, !integration.integrations.isEmpty {
            details.append(integration.integrations.map(\.name).joined(separator: ", "))
        }
        if integration.isCustom {
            details.append(
                integration.replacesBuiltIn
                    ? FrontendStrings.uiPanelConfigIntegrationsConfigEntryCustomOverwritesCore
                    : FrontendStrings.uiPanelConfigIntegrationsConfigEntryCustomIntegration
            )
        }
        if integration.isCloud {
            details.append(FrontendStrings.uiPanelConfigIntegrationsConfigEntryDependsOnCloud)
        }
        if !integration.isBrand, !integration.isListed, integration.type != .helper {
            details.append(FrontendStrings.uiPanelConfigIntegrationsConfigEntryYamlLabel)
        }
        self.init(
            domain: integration.domain,
            title: integration.name,
            details: details,
            accessory: leadsToPage ? .page : .add
        )
    }
}

#Preview {
    List {
        AddIntegrationRow(domain: "matter", title: "Add Matter device", accessory: .page)
        AddIntegrationRow(
            IntegrationDescription(domain: "roborock", name: "Roborock", hasConfigFlow: true, isCloud: true),
            leadsToPage: false,
            isDiscovered: true
        )
    }
}
