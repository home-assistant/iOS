import HADashboardPanelsKit
import Shared
import SwiftUI

/// The list of "Add integration" (`ha-integration-browse-pane` and the list beside it): first what
/// adds a device, the discovered ones and the protocols the server has, then every brand and
/// integration. A search finds brands, integrations and helpers.
struct AddIntegrationList<Host: DashboardIntegrationsHost>: View {
    @ObservedObject var host: Host
    @ObservedObject var model: AddIntegrationModel
    let descriptions: IntegrationDescriptions
    let onFinish: (DataEntryFlowStep?) -> Void
    @State private var query = ""
    /// The search's groups that show everything they found.
    @State private var expanded: Set<AddIntegrationSearchSection> = []
    @State private var destination: AddIntegrationDestination?

    var body: some View {
        let searched = query.trimmingCharacters(in: .whitespaces)
        HAInsetList {
            if searched.isEmpty {
                if !model.discovered.isEmpty || !model.protocols.isEmpty {
                    Section(FrontendStrings.uiPanelConfigIntegrationsAddADevice) {
                        if !model.discovered.isEmpty {
                            Button {
                                destination = .discovered
                            } label: {
                                HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                                    Image(uiImage: MaterialDesignIcons.radarIcon.image(
                                        ofSize: CGSize(width: 30, height: 30),
                                        color: .label
                                    ))
                                    .accessibilityHidden(true)
                                    Text(FrontendStrings.uiPanelConfigIntegrationsDiscovered)
                                    Spacer(minLength: .zero)
                                    Text(model.discovered.count, format: .number)
                                        .haTextStyle(.secondary)
                                    Image(systemSymbol: .chevronForward)
                                        .font(.footnote.weight(.semibold))
                                        .foregroundStyle(.tertiary)
                                        .accessibilityHidden(true)
                                }
                                .contentShape(Rectangle())
                                .accessibilityElement(children: .combine)
                            }
                            .haTextStyle(.primary)
                        }
                        ForEach(model.protocols, id: \.self) { added in
                            AddIntegrationPickButton(model: model, destination: $destination) {
                                await model.addDevice(added)
                            } label: {
                                AddIntegrationRow(
                                    domain: added.rawValue,
                                    title: added.addDeviceTitle,
                                    accessory: .page
                                )
                            }
                        }
                    }
                }
                Section(FrontendStrings.uiPanelConfigIntegrationsAllBrands) {
                    ForEach(model.offered) { integration in
                        AddIntegrationPickButton(model: model, destination: $destination) {
                            await model.pick(integration)
                        } label: {
                            AddIntegrationRow(
                                integration,
                                leadsToPage: model.leadsToPage(integration),
                                isDiscovered: model.isDiscovered(integration)
                            )
                        }
                    }
                }
            } else {
                let results = descriptions.search(searched)
                if results.isEmpty {
                    Text(FrontendStrings.format(
                        FrontendStrings.uiPanelConfigIntegrationsSearchNoResults,
                        ["term": searched]
                    ))
                    .haTextStyle(.secondary)
                }
                ForEach(AddIntegrationSearchSection.allCases) { section in
                    let found = section.found(in: results)
                    let hidden = AddIntegrationSearchSection.hiddenCount(
                        of: found.count,
                        isExpanded: expanded.contains(section)
                    )
                    if !found.isEmpty {
                        Section(section.title) {
                            ForEach(found.prefix(found.count - hidden)) { integration in
                                AddIntegrationPickButton(model: model, destination: $destination) {
                                    await model.pick(integration)
                                } label: {
                                    AddIntegrationRow(
                                        integration,
                                        leadsToPage: section == .helper || model.leadsToPage(integration),
                                        isDiscovered: model.isDiscovered(integration),
                                        listsIntegrations: section == .brand
                                    )
                                }
                            }
                            if hidden > 0 {
                                Button(FrontendStrings.format(
                                    FrontendStrings.uiPanelConfigIntegrationsSearchShowMore,
                                    ["count": hidden]
                                )) {
                                    expanded.insert(section)
                                }
                            }
                        }
                    }
                }
            }
        }
        // Always in sight, as in the frontend: the list is long, and its tab bar has a search of its own.
        .searchable(
            text: $query,
            placement: .navigationBarDrawer(displayMode: .always),
            prompt: FrontendStrings.uiPanelConfigIntegrationsSearchAll
        )
        .onChange(of: query) { _ in
            expanded = []
        }
        .addIntegrationDestination($destination, host: host, model: model, onFinish: onFinish)
        // Again whenever a device is discovered or set up.
        .task(id: host.discoveredFlowIds) {
            await model.loadDiscovered()
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        AddIntegrationList(
            host: host,
            model: AddIntegrationModel(host: host),
            descriptions: IntegrationDescriptions(integrations: [], helpers: []),
            onFinish: { _ in }
        )
    }
    .environmentObject(host.context)
}
