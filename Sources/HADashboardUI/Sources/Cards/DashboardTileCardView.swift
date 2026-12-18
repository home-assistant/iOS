import HAKit
import SFSafeSymbols
import SwiftUI

/// A tile for one entity: the app's side of the frontend's `hui-tile-card`, which maps the entity's
/// state onto ``HATileCard``.
struct DashboardTileCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    @State private var picture: UIImage?

    private let card: HADashboardTileCard

    init(card: HADashboardTileCard, entity: DashboardEntityObservable) {
        self.card = card
        self.entity = entity
    }

    /// The marker on the tile's icon: for a thermostat, what it is doing right now, in the colour
    /// of the mode that goes with it.
    private static func badge(for entity: HAEntity?) -> HATileBadge? {
        guard let entity, entity.domain == Domain.climate.rawValue,
              let action = (entity.attributes.dictionary["hvac_action"] as? String).flatMap(HvacAction.init(rawValue:)),
              let icon = action.icon else {
            return nil
        }
        return HATileBadge(
            icon: icon,
            color: FrontendColors(rawValue: "--state-climate-\(action.mode)-color")?.color ?? .haDisabled
        )
    }

    /// Where the entity's picture is, for a tile that shows it in place of its icon: the
    /// frontend's `getTileImageUrl`.
    private func picturePath(of entity: HAEntity?) -> String? {
        guard card.showsEntityPicture, let attributes = entity?.attributes.dictionary else {
            return nil
        }
        let path = attributes["entity_picture_local"] as? String ?? attributes["entity_picture"] as? String
        return path.flatMap { $0.isEmpty ? nil : $0 }
    }

    var body: some View {
        let presenter = context.presenter
        let state = entity.entity
        let domain = DashboardEntityState.domain(of: card.entity)
        // An icon without an action of its own is part of the tile, and a tap on it is the tile's.
        let iconAction = card.iconTapAction
            ??
            (
                Domain(rawValue: domain)
                    .map { $0.togglesOnTap || $0.tileIconPresses } == true ? .toggle : HADashboardAction.none
            )
        let isInline = card.featuresPosition == .inline && !card.isVertical
        // Every feature takes room: one with no native control yet is drawn as a note.
        let modelled = card.features
        let hold = DashboardHold(configured: card.holdAction, hasFeatures: !card.features.isEmpty)
        let holdAction: HADashboardAction? = if case let .action(action) = hold { action } else { nil }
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
            // The colour already says whether the entity is active or at rest.
            isActive: true,
            onTap: {
                context.run(
                    card.tapAction,
                    entityId: card.entity,
                    fallback: .moreInfo(entityId: nil),
                    doubleTap: card.doubleTapAction
                )
            },
            onIconTap: iconAction.isActionable ? { context.run(iconAction, entityId: card.entity) } : nil,
            onHold: holdAction.map { action in { context.run(action, entityId: card.entity) } },
            showsIconBackground: iconAction.isActionable,
            badge: Self.badge(for: state),
            image: picture.map(Image.init(uiImage:)),
            imageCornerRadius: Domain(rawValue: domain)?.tilePictureCornerRadius
                ?? DesignSystem.CornerRadius.oneAndHalf,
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
        .task(id: picturePath(of: state)) {
            guard let path = picturePath(of: state) else {
                picture = nil
                return
            }
            picture = await context.loadImage(.serverPath(path))
        }
        // Held, a tile offers what a tap on it and on its icon do, as a menu of the system's. A
        // tile with features is left alone: a hold on one of its sliders is the start of a drag.
        // So is a tile whose configuration says what a hold does, `none` included: the frontend's
        // word on it replaces the menu.
        .contextMenu {
            if hold == .menu {
                Button {
                    context.run(.moreInfo(entityId: card.entity))
                } label: {
                    Label(context.strings.details, systemSymbol: .infoCircle)
                }
                if Domain(rawValue: domain)?.togglesOnTap == true, state != nil {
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
