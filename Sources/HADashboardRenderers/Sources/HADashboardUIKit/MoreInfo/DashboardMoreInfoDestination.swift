/// A screen pushed onto an entity's details: one of the screens behind its first one, or the
/// details of another entity, which a related entity's row opens in the same sheet as the
/// frontend's dialog opens it in the same dialog (`_parentEntityIds`), with a way back.
///
/// It can also be a page of the server's settings the host draws (the entity's device, its area,
/// its integration), which a row of the details pushes onto them rather than under them.
struct DashboardMoreInfoDestination: Hashable {
    let entityId: String
    /// The screen of the entity's details; `nil` for its details themselves.
    let route: DashboardMoreInfoRoute?
    /// The address of a page the host draws, shown in place of a screen of the details.
    var address: String?
}
