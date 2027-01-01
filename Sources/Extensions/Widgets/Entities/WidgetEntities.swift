import AppIntents
import Shared
import SwiftUI
import WidgetKit

/// A grid of entity tiles the user picks one by one: a server, then as many of its entities as
/// the family holds.
///
/// Each tile behaves like the frontend's tile card. The icon runs the entity's own action when
/// the widget can perform it in place (toggle a light, lock or unlock a lock by its state, press
/// a button, activate a scene), and the rest of the tile opens the entity in the app. Entities
/// the widget can't act on — sensors, media players — open in the app from both halves. States
/// are always shown; the only display option the configuration offers is the last update time.
@available(iOS 17, macOS 14, *)
struct WidgetEntities: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: WidgetsKind.entities.rawValue,
            provider: WidgetEntitiesTimelineProvider()
        ) { content(for: $0) }
            .contentMarginsDisabledIfAvailable()
            .configurationDisplayName(L10n.Widgets.Entities.title)
            .description(L10n.Widgets.Entities.description)
            .supportedFamilies(WidgetEntitiesSupportedFamilies.families)
            .disfavoredInCarPlayIfAvailable(for: WidgetEntitiesSupportedFamilies.families)
    }

    func content(for timelineEntry: WidgetEntitiesEntry) -> some View {
        WidgetBasicContainerView(
            emptyViewGenerator: {
                AnyView(WidgetEmptyStateView(message: L10n.Widgets.Entities.notConfigured))
            },
            contents: modelsForWidget(
                items: timelineEntry.items,
                infoProvider: timelineEntry.magicItemInfoProvider,
                states: timelineEntry.entitiesState
            ),
            type: .custom,
            showLastUpdate: timelineEntry.showLastUpdateTime,
            showServerName: timelineEntry.serverName != nil,
            serverName: timelineEntry.serverName,
            widgetKind: .entities
        )
    }

    /// States are not optional for this widget, so every tile that has a state shows it and takes
    /// the icon color the frontend gives that state.
    func modelsForWidget(
        items: [MagicItem],
        infoProvider: MagicItemProviderProtocol,
        states: [MagicItem: WidgetEntityState],
        tileActionDefaults: WidgetTileActionDefaults = Current.settingsStore.widgetTileActionDefaults
    ) -> [WidgetBasicViewModel] {
        items.map { magicItem in
            let info = infoProvider.getInfo(for: magicItem)
            let state: WidgetEntityState? = states[magicItem]

            let icon: MaterialDesignIcons = {
                if let info {
                    return magicItem.icon(info: info)
                } else {
                    return .gridIcon
                }
            }()

            // The icon takes the color home-assistant/frontend gives the entity — its domain's and
            // device class's `--state-…` palette. A tile whose state has not arrived yet keeps the
            // app's tint.
            let iconColor: Color = {
                guard let state else { return Color.haPrimary }
                return state.iconColor(domain: magicItem.domain)
            }()

            let title: String = {
                if let info {
                    return magicItem.name(info: info)
                } else {
                    return magicItem.id
                }
            }()

            // The icon controls the entity and the rest of the tile opens it, the way the
            // frontend's tile card behaves. An entity the widget can't act on has both halves
            // opening it, so there is nothing to split and the tile stays a single control.
            let iconInteractionType = magicItem.widgetInteractionType(defaults: tileActionDefaults)
            let tapInteractionType = magicItem.widgetTapInteractionType(defaults: tileActionDefaults)
            let isSplit = iconInteractionType != tapInteractionType
            return WidgetBasicViewModel(
                id: magicItem.serverUniqueId,
                title: title,
                subtitle: state?.value,
                area: infoProvider.getAreaName(for: magicItem),
                interactionType: isSplit ? tapInteractionType : iconInteractionType,
                iconInteractionType: isSplit ? iconInteractionType : nil,
                icon: icon,
                showIconBackground: magicItem.controlsEntityFromWidget(defaults: tileActionDefaults),
                textColor: Color(uiColor: .label),
                iconColor: iconColor,
                backgroundColor: Color.tileBackground,
                useCustomColors: false,
                showConfirmation: false,
                requiresConfirmation: false,
                optimisticToggle: .init(domain: magicItem.domain, state: state)
            )
        }
    }
}

enum WidgetEntitiesSupportedFamilies {
    static var families: [WidgetFamily] {
        [.systemSmall, .systemMedium, .systemLarge] + WidgetFamily.extraLarges
    }
}
