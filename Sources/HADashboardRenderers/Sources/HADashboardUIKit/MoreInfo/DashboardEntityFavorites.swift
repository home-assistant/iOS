import HAKit

/// The favourites an entity's details show and edit, as its registry entry saves them or, for one
/// that saves none, as the entity comes with them.
enum DashboardEntityFavorites {
    /// - Parameter entry: the entity's registry entry, as `config/entity_registry/get` gives it.
    static func values(
        _ kind: EntityFavoritesKind,
        entry: HADashboardValue?,
        entity: HAEntity
    ) -> [HADashboardValue] {
        if kind == .colors {
            return LightFavoriteColor.favorites(entry: entry, light: entity).map { .object($0.serviceData) }
        }
        return EntityFavorites.positionsFeature(kind, domain: Domain(entityId: entity.entityId))?
            .positions(settings: entry)
            .map(HADashboardValue.number) ?? []
    }

    /// Every list the entity keeps.
    static func all(entry: HADashboardValue?, entity: HAEntity) -> [EntityFavoritesKind: [HADashboardValue]] {
        EntityFavorites.kinds(of: entity).reduce(into: [:]) { lists, kind in
            lists[kind] = values(kind, entry: entry, entity: entity)
        }
    }
}
