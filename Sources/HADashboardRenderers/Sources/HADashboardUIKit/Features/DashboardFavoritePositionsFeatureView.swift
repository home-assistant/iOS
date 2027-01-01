import HAKit
import SwiftUI

/// The positions a cover or a valve is often sent to, the one it is at picked: the app's side of
/// the frontend's `HuiNumericFavoriteCardFeatureBase`, for `cover-position-favorite`,
/// `cover-tilt-favorite` and `valve-position-favorite`.
///
/// The positions are read from the entity's settings, which its details edit. As many show as fit
/// the row. The one tapped is picked at once, until the entity moves.
struct DashboardFavoritePositionsFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    private let favorites: FavoritePositionsFeature
    /// The entity's entry in the entity registry, where its favourites are saved.
    @State private var settings: HADashboardValue?
    /// The position tapped and not yet reached.
    @State private var pending: Double?

    init(favorites: FavoritePositionsFeature, entity: DashboardEntityObservable) {
        self.favorites = favorites
        self.entity = entity
    }

    var body: some View {
        Group {
            if let state = entity.entity, favorites.supports(state) {
                let positions = favorites.positions(settings: settings)
                let current = favorites.value(of: state)
                let label = switch (favorites.domain, favorites.isTilt) {
                case (.valve, _): context.strings.valveFavoritePositions
                case (_, true): context.strings.coverFavoriteTiltPositions
                default: context.strings.coverFavoritePositions
                }
                if !positions.isEmpty {
                    GeometryReader { proxy in
                        let visible = positions.prefix(FavoritePositionsFeature.visibleCount(width: proxy.size.width))
                        HAControlSelect(
                            options: visible.map { position in
                                HAControlSelectOption(
                                    id: FavoritePositionsFeature.id(position),
                                    label: FavoritePositionsFeature.text(position)
                                )
                            },
                            selection: Binding(
                                get: { (pending ?? current).map(FavoritePositionsFeature.id) },
                                set: { id in
                                    guard let position = visible
                                        .first(where: { FavoritePositionsFeature.id($0) == id }),
                                        position != pending ?? current else {
                                        return
                                    }
                                    pending = position
                                    context.callService(
                                        domain: favorites.domain,
                                        service: favorites.service,
                                        entityId: state.entityId,
                                        data: favorites.data(for: position)
                                    )
                                }
                            ),
                            isDisabled: favorites.isDisabled(state),
                            tint: context.presenter.color(entity: state),
                            thickness: DashboardCardFeaturesView.height,
                            padding: .zero
                        )
                    }
                    .frame(height: DashboardCardFeaturesView.height)
                    .accessibilityElement(children: .contain)
                    .accessibilityLabel(Text(label))
                    .onChange(of: current) { _ in
                        pending = nil
                    }
                    .dashboardPendingChoice($pending)
                }
            }
        }
        .task(id: entity.entityId) {
            settings = await context.loadEntitySettings(entity.entityId)
        }
    }
}

#Preview {
    VStack {
        if let favorites = FavoritePositionsFeature(kind: .coverPositionFavorite) {
            DashboardFavoritePositionsFeatureView(
                favorites: favorites,
                entity: DashboardPreviewFixtures.context.states.observable(for: "cover.blinds")
            )
        }
        if let favorites = FavoritePositionsFeature(kind: .valvePositionFavorite) {
            DashboardFavoritePositionsFeatureView(
                favorites: favorites,
                entity: DashboardEntityObservable(
                    entityId: "valve.garden",
                    entity: DashboardPreviewFixtures.entity("valve.garden", "open", [
                        "supported_features": 4,
                        "current_position": 25,
                    ])
                )
            )
        }
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
