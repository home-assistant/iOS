import Foundation

/// What the areas page presents: the editor of a new area or floor, or of a floor that exists,
/// or the order of the floors and areas.
enum RegistriesAreasTarget: Identifiable {
    case newArea
    case newFloor
    case floor(floorId: String)
    case reorder

    var id: String {
        switch self {
        case .newArea: "new-area"
        case .newFloor: "new-floor"
        case let .floor(floorId): "floor-\(floorId)"
        case .reorder: "reorder"
        }
    }
}
