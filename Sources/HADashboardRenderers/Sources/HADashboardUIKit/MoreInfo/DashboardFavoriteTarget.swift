/// The favourite being edited, added or deleted: which list it is in, and where. No place for one
/// that is being added.
struct DashboardFavoriteTarget: Identifiable, Equatable {
    let kind: EntityFavoritesKind
    let index: Int?

    var id: String { "\(kind.rawValue)-\(index.map(String.init) ?? "new")" }
}
