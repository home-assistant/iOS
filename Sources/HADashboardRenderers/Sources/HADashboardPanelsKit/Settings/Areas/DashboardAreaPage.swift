import HADashboardUIKit
import SwiftUI

/// An area's page of Home Assistant's settings (`ha-config-area-page`), drawn the way the app's
/// settings are: its picture, its devices, the entities linked to it directly, and its automations, scenes
/// and scripts, those assigned to it apart from those that only act on it.
public struct DashboardAreaPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var host: Host
    private let areaId: String
    /// Opens the area's editor from its picture, `nil` for a page that only shows the area.
    private let onEdit: (() -> Void)?
    @State private var registries: ConfigRegistries?
    @State private var related = RelatedItems()
    @State private var hasFailed = false

    public init(host: Host, areaId: String, onEdit: (() -> Void)? = nil) {
        self.host = host
        self.areaId = areaId
        self.onEdit = onEdit
    }

    private var area: DashboardArea? {
        context.hass.area(areaId)
    }

    public var body: some View {
        Group {
            if area == nil {
                HAEmptyStateView(icon: .textureBoxIcon, description: strings.config.areaNotFound) {}
            } else if let registries {
                list(registries)
            } else if hasFailed {
                HAEmptyStateView(icon: .alertCircleOutlineIcon, description: strings.config.loadFailed) {}
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle(area?.name ?? "")
        .navigationBarTitleDisplayMode(.large)
        .task(id: areaId) {
            await load()
        }
    }

    private func list(_ registries: ConfigRegistries) -> some View {
        let members = AreaMembers(
            areaId: areaId,
            devices: registries.devices,
            entities: registries.entities,
            related: related,
            name: { $0.displayName ?? strings.config.unnamedDevice }
        )
        return HAInsetList {
            if let area {
                DashboardAreaPagePicture(area: area, onEdit: onEdit)
            }
            Section(strings.config.devicesTitle) {
                if members.devices.isEmpty {
                    DashboardConfigEmptyRow(text: strings.config.devicesNone)
                }
                ForEach(members.devices) { device in
                    DashboardDeviceLink(host: host, device: device, registries: registries)
                }
            }
            Section(strings.config.areaEntities) {
                if members.entities.isEmpty {
                    DashboardConfigEmptyRow(text: strings.config.areaNoEntities)
                }
                ForEach(sorted(members.entities)) { entity in
                    DashboardEntityStateRow(entityId: entity.entityId)
                }
            }
            ForEach(AreaMembers.automationDomains, id: \.self) { domain in
                automationSection(domain, members: members)
            }
        }
        .refreshable {
            await load()
        }
    }

    /// The entities by the name their rows show.
    private func sorted(_ entities: [ConfigEntity]) -> [ConfigEntity] {
        entities.sorted {
            context.entityName($0.entityId).localizedStandardCompare(context.entityName($1.entityId))
                == .orderedAscending
        }
    }

    @ViewBuilder
    private func automationSection(_ domain: Domain, members: AreaMembers) -> some View {
        let assigned = members.assigned[domain] ?? []
        let targeting = members.targeting[domain] ?? []
        let (heading, none) = switch domain {
        case .scene: (strings.config.scenesHeading, strings.config.scenesNone)
        case .script: (strings.config.scriptsHeading, strings.config.scriptsNone)
        default: (strings.config.automationsHeading, strings.config.automationsNone)
        }
        if assigned.isEmpty, targeting.isEmpty {
            Section(heading) {
                DashboardConfigEmptyRow(text: none)
            }
        } else {
            if !assigned.isEmpty {
                Section {
                    ForEach(assigned, id: \.self) { entityId in
                        DashboardAutomationLink(host: host, entityId: entityId)
                    }
                } header: {
                    Text(heading) + Text(verbatim: " · ") + Text(strings.config.areaAssigned)
                }
            }
            if !targeting.isEmpty {
                Section {
                    ForEach(targeting, id: \.self) { entityId in
                        DashboardAutomationLink(host: host, entityId: entityId)
                    }
                } header: {
                    Text(heading) + Text(verbatim: " · ") + Text(strings.config.areaTargeting)
                }
            }
        }
    }

    private func load() async {
        let registries = await ConfigRegistries.load(from: host)
        let related = await host.config(.related(.area, id: areaId), RelatedItems.init(value:))
        hasFailed = registries == nil
        self.registries = registries ?? self.registries
        self.related = related ?? self.related
    }
}

#Preview {
    NavigationStack {
        DashboardAreaPage(
            host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
            areaId: "living_room"
        )
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
