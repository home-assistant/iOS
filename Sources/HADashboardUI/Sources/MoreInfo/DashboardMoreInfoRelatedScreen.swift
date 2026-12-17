import HAKit
import SwiftUI

/// What an entity has to do with: its device, its area, its integration, and the groups, scenes,
/// automations and scripts it is part of. The app's side of the frontend's `ha-related-items`.
///
/// An entity among them opens its own details; a device, an area or an integration opens its
/// page of the frontend's settings.
struct DashboardMoreInfoRelatedScreen: View {
    @EnvironmentObject private var context: DashboardContext
    @State private var related: [RelatedItemKind: [String]]?

    let entityId: String

    var body: some View {
        Group {
            if let related {
                if related.values.allSatisfy(\.isEmpty) {
                    HAEmptyStateView(icon: .linkVariantIcon, heading: context.strings.relatedEmpty)
                } else {
                    List {
                        ForEach(RelatedItemKind.allCases.filter { related[$0]?.isEmpty == false }, id: \.self) { kind in
                            Section(context.strings.relatedKind(kind)) {
                                ForEach(related[kind] ?? [], id: \.self) { id in
                                    Button {
                                        open(id, of: kind)
                                    } label: {
                                        HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                                            MaterialDesignIconsImage(icon: icon(of: id, kind: kind), size: 24)
                                                .foregroundStyle(Color.haPrimary)
                                            Text(name(of: id, kind: kind))
                                                .foregroundStyle(Color(uiColor: .label))
                                            Spacer(minLength: .zero)
                                            Image(systemSymbol: .chevronForward)
                                                .font(.footnote.weight(.semibold))
                                                .foregroundStyle(.tertiary)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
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

    private func open(_ id: String, of kind: RelatedItemKind) {
        if let path = kind.settingsPath(for: id) {
            context.perform(.navigate(path: path))
        } else {
            context.perform(.moreInfo(entityId: id))
        }
    }

    private func name(of id: String, kind: RelatedItemKind) -> String {
        switch kind {
        case .device: context.hass.devices[id]?.displayName ?? id
        case .area: context.hass.area(id)?.name ?? id
        case .integration: id
        case .entity, .group, .scene, .automation, .script:
            context.presenter.name(entityId: id, entity: context.states.entity(id))
        }
    }

    private func icon(of id: String, kind: RelatedItemKind) -> MaterialDesignIcons {
        switch kind {
        case .device: .devicesIcon
        case .area:
            context.hass.area(id)?.icon.map {
                MaterialDesignIcons(serversideValueNamed: $0, fallback: .textureBoxIcon)
            } ?? .textureBoxIcon
        case .integration: .puzzleIcon
        case .entity, .group, .scene, .automation, .script:
            context.presenter.icon(entityId: id, entity: context.states.entity(id))
        }
    }
}

#Preview {
    NavigationStack {
        DashboardMoreInfoRelatedScreen(entityId: "light.ceiling")
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
