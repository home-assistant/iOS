/// A screen of an entity's details behind its first one: what the buttons of the frontend's
/// dialog header open (`MoreInfoView` in `ha-more-info-dialog`).
enum DashboardMoreInfoRoute: String, Hashable, CaseIterable {
    case history
    case settings
    case related
    case details
    case addTo = "add_to"
    /// The areas a vacuum can be sent to clean, behind its "Cleaning · By area" button.
    case vacuumCleanAreas = "vacuum_clean_areas"
    /// The favourite colours or positions, to edit: the edit mode of the frontend's details.
    case favorites
    /// The form that gives the favourites to other entities.
    case copyFavorites = "copy_favorites"
}
