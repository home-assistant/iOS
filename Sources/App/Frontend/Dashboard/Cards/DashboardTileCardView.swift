import HAKit
import SFSafeSymbols
import Shared
import SwiftUI

/// A tile for one entity: the app's side of the frontend's `hui-tile-card`, which maps the entity's
/// state onto ``HATileCard``.
struct DashboardTileCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable

    private let card: HADashboardTileCard

    init(card: HADashboardTileCard, entity: DashboardEntityObservable) {
        self.card = card
        self.entity = entity
    }

    /// `DOMAINS_TOGGLE`: the domains whose tile icon toggles the entity unless the card says
    /// otherwise.
    private static let toggleDomains: Set<String> = [
        "fan", "input_boolean", "light", "switch", "group", "automation", "humidifier", "valve",
    ]

    /// The domains with nothing to toggle whose icon still acts: a tap on it is a press.
    private static let pressDomains: Set<String> = ["button", "input_button", "scene"]

    /// What a thermostat is doing, by its `hvac_action`: the frontend's
    /// `CLIMATE_HVAC_ACTION_ICONS`, each with the mode whose colour it takes.
    private static let climateActions: [String: (icon: MaterialDesignIcons, mode: String)] = [
        "cooling": (.snowflakeIcon, "cool"),
        "defrosting": (.snowflakeMeltIcon, "heat"),
        "drying": (.waterPercentIcon, "dry"),
        "fan": (.fanIcon, "fan_only"),
        "heating": (.fireIcon, "heat"),
        "idle": (.clockOutlineIcon, "off"),
        "preheating": (.heatWaveIcon, "heat"),
    ]

    /// The marker on the tile's icon: for a thermostat, what it is doing right now.
    private static func badge(for entity: HAEntity?) -> HATileBadge? {
        guard let entity, entity.domain == "climate",
              let action = entity.attributes.dictionary["hvac_action"] as? String,
              let badge = climateActions[action] else {
            return nil
        }
        return HATileBadge(
            icon: badge.icon,
            color: FrontendColors(rawValue: "--state-climate-\(badge.mode)-color")?.color ?? .haDisabled
        )
    }

    var body: some View {
        let presenter = context.presenter
        let state = entity.entity
        let domain = DashboardEntityState.domain(of: card.entity)
        // An icon without an action of its own is part of the tile, and a tap on it is the tile's.
        let iconAction = card.iconTapAction
            ??
            (
                Self.toggleDomains.contains(domain) || Self.pressDomains.contains(domain) ? .toggle : HADashboardAction
                    .none
            )
        let isInline = card.featuresPosition == .inline && !card.isVertical
        let modelled = card.features.filter { feature in
            if case .unknown = feature.kind {
                return false
            }
            return true
        }
        HATileCard(
            icon: presenter.icon(entityId: card.entity, entity: state, override: card.icon),
            color: presenter.color(entity: state, override: card.color),
            primary: presenter.text(
                card.primary,
                defaultParts: [],
                entityId: card.entity,
                entity: state
            ) ?? presenter.name(entityId: card.entity, entity: state),
            secondary: presenter.text(
                card.secondary,
                defaultParts: DashboardEntityPresenter.defaultStateParts(forDomain: domain),
                entityId: card.entity,
                entity: state
            ),
            vertical: card.isVertical,
            // A colour the theme has for the state itself shows on a tile at rest too.
            isActive: presenter.isActive(state) || (card.color == nil && presenter.stateColor(state) != nil),
            onTap: {
                context.run(card.tapAction, entityId: card.entity, fallback: .moreInfo(entityId: nil))
            },
            onIconTap: iconAction.isActionable ? { context.run(iconAction, entityId: card.entity) } : nil,
            showsIconBackground: iconAction.isActionable,
            badge: Self.badge(for: state),
            inlineFeature: isInline && !modelled.isEmpty
                ? AnyView(DashboardCardFeaturesView(features: Array(modelled.prefix(1)), entity: entity))
                : nil
        ) {
            if isInline {
                // The first feature is beside the name; the rest go under it two to a row.
                DashboardCardFeaturesView(features: Array(modelled.dropFirst()), entity: entity, columns: 2)
            } else {
                DashboardCardFeaturesView(features: card.features, entity: entity)
            }
        }
        // Held, a tile offers what a tap on it and on its icon do, as a menu of the system's. A
        // tile with features is left alone: a hold on one of its sliders is the start of a drag.
        .contextMenu {
            if card.features.isEmpty {
                Button {
                    context.run(.moreInfo(entityId: card.entity))
                } label: {
                    Label(L10n.NativeHome.Tile.details, systemSymbol: .infoCircle)
                }
                if Self.toggleDomains.contains(domain), state != nil {
                    Button {
                        context.run(.toggle, entityId: card.entity)
                    } label: {
                        Label(
                            presenter.isActive(state)
                                ? HADesignSystemEnvironment.current.strings.turnOff
                                : HADesignSystemEnvironment.current.strings.turnOn,
                            systemSymbol: .power
                        )
                    }
                }
            }
        }
    }
}

#Preview {
    VStack {
        DashboardTileCardView(
            card: DashboardPreviewFixtures.tile("light.ceiling", features: ["light-brightness"]),
            entity: DashboardPreviewFixtures.context.states.observable(for: "light.ceiling")
        )
        DashboardTileCardView(
            card: DashboardPreviewFixtures.tile("climate.living_room", features: ["target-temperature"]),
            entity: DashboardPreviewFixtures.context.states.observable(for: "climate.living_room")
        )
        DashboardTileCardView(
            card: DashboardPreviewFixtures.tile("lock.front_door"),
            entity: DashboardPreviewFixtures.context.states.observable(for: "lock.front_door")
        )
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
