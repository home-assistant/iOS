import HAKit
import SwiftUI

/// What an entity has to do with: where it is and what it belongs to (its floor, area, device
/// and integration), then the groups, scenes, automations and scripts it is part of. The app's
/// side of the frontend's `ha-more-info-related`, drawn as the frontend draws it.
///
/// An entity among them opens its own details. A floor, an area, a device or an integration
/// leads to its page of the server's settings: pushed onto these details when the host draws it,
/// so that it shows over the sheet rather than under it.
struct DashboardMoreInfoRelatedScreen: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardMoreInfoPush) private var push
    @Environment(\.dashboardConfigDestination) private var configDestination
    @State private var related: [RelatedItemKind: [String]]?

    let entityId: String

    /// The kinds the frontend leaves out of the lists under "Context", which already has them.
    private static let contextKinds: Set<RelatedItemKind> = [.device, .area, .integration]

    var body: some View {
        let places = contextEntries
        let kinds = RelatedItemKind.allCases.filter {
            !Self.contextKinds.contains($0) && related?[$0]?.isEmpty == false
        }
        ScrollView {
            VStack(spacing: DesignSystem.Spaces.three) {
                if !places.isEmpty {
                    HAGroupedList(header: context.strings.relatedContext) {
                        ForEach(places) { place in
                            if let path = place.path {
                                HAListItemButton(label: place.label, value: place.value, valueIcon: place.icon) {
                                    DashboardMoreInfoPageLink(
                                        entityId: entityId,
                                        context: context,
                                        destination: configDestination,
                                        push: push
                                    ).open(path)
                                }
                            } else {
                                HAListItemValue(label: place.label, value: place.value)
                            }
                        }
                    }
                }
                if related == nil {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                        .padding(DesignSystem.Spaces.three)
                } else if places.isEmpty, kinds.isEmpty {
                    HAEmptyStateView(icon: .linkVariantIcon, heading: context.strings.relatedEmpty)
                }
                ForEach(kinds, id: \.self) { kind in
                    HAGroupedList(header: context.strings.relatedKind(kind)) {
                        ForEach(related?[kind] ?? [], id: \.self) { id in
                            HAListItemButton(
                                headline: context.presenter.name(entityId: id, entity: context.states.entity(id)),
                                icon: context.presenter.icon(entityId: id, entity: context.states.entity(id))
                            ) {
                                // The row has a chevron: the entity's details are pushed onto
                                // these, as the frontend's dialog opens them in itself with a way
                                // back. Outside an entity's details, they are opened as anywhere.
                                if let push {
                                    push(DashboardMoreInfoDestination(entityId: id, route: nil))
                                } else {
                                    context.perform(.moreInfo(entityId: id))
                                }
                            }
                        }
                    }
                }
            }
            .padding(DesignSystem.Spaces.three)
        }
        .haThemedText()
        .haDialogSurface()
        .haThemedNavigationTitle()
        .navigationTitle(context.strings.moreInfoRelated)
        .navigationBarTitleDisplayMode(.inline)
        .task(id: entityId) {
            let start = ContinuousClock.now
            let reply = await context.loadRelatedItems(entityId)
            await DashboardPushTransition.settle(since: start)
            related = Dictionary(uniqueKeysWithValues: RelatedItemKind.allCases.map { kind in
                (kind, reply?[kind.rawValue]?.arrayValue?.compactMap(\.stringValue) ?? [])
            })
        }
    }

    /// Where the entity is and what it belongs to, as the registries say: `getEntityContext`.
    private var contextEntries: [RelatedContextEntry] {
        let place = context.hass.context(of: entityId)
        var entries: [RelatedContextEntry] = []
        if let floor = place.floor {
            entries.append(RelatedContextEntry(
                label: context.strings.relatedFloor,
                value: floor.name,
                icon: MaterialDesignIcons(serversideValueNamed: floor.displayIcon, fallback: .homeIcon),
                path: "/config/areas/dashboard"
            ))
        }
        if let area = place.area {
            entries.append(RelatedContextEntry(
                label: context.strings.relatedArea,
                value: area.name,
                icon: area.icon.map { MaterialDesignIcons(serversideValueNamed: $0, fallback: .textureBoxIcon) }
                    ?? .textureBoxIcon,
                path: RelatedItemKind.area.settingsPath(for: area.areaId)
            ))
        }
        if let device = place.device, let deviceName = device.displayName {
            entries.append(RelatedContextEntry(
                label: context.strings.relatedDevice,
                value: deviceName,
                icon: .devicesIcon,
                path: RelatedItemKind.device.settingsPath(for: device.id)
            ))
        }
        if let platform = place.entry?.platform, !platform.isEmpty {
            entries.append(RelatedContextEntry(
                label: context.strings.relatedIntegration,
                value: context.presenter.integrationName(platform),
                icon: .puzzleIcon,
                path: RelatedItemKind.integration.settingsPath(for: platform)
            ))
        }
        return entries
    }
}

#Preview {
    NavigationStack {
        DashboardMoreInfoRelatedScreen(entityId: "light.ceiling")
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
