import Shared

/// The areas of a floor, or those on none, in the order they have in Home Assistant.
struct TVAreaGroup: Identifiable, Equatable {
    let id: String
    /// The floor's name. `nil` for the areas on none.
    let name: String?
    let areas: [DashboardArea]

    /// Every area: floor by floor, then the ones on none. A floor with no areas is left out.
    static func groups(floors: [DashboardFloor], areas: [DashboardArea]) -> [TVAreaGroup] {
        let order = RegistriesAreasOrder(floors: floors, areas: areas)
        let byId = Dictionary(areas.map { ($0.areaId, $0) }) { first, _ in first }
        let names = Dictionary(floors.map { ($0.floorId, $0.name) }) { first, _ in first }
        let onFloors = order.floors.map { floor in
            TVAreaGroup(id: floor.id, name: names[floor.id], areas: floor.areas.compactMap { byId[$0] })
        }
        let others = TVAreaGroup(id: "", name: nil, areas: order.areas.compactMap { byId[$0] })
        return (onFloors + [others]).filter { !$0.areas.isEmpty }
    }
}
