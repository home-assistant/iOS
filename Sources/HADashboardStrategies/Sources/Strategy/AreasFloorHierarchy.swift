import Foundation
import HADashboardKit

/// The areas of a home grouped by floor: the frontend's `getAreasFloorHierarchy`.
public struct AreasFloorHierarchy: Equatable, Sendable {
    /// Every floor in order, with the areas on it. A floor with no areas is still listed.
    public let floors: [Floor]
    /// The areas that are on no floor.
    public let areas: [String]

    public struct Floor: Equatable, Sendable {
        public let id: String
        public let areas: [String]
    }

    public init(floors: [DashboardFloor], areas: [DashboardArea]) {
        var areasByFloor: [String: [String]] = [:]
        var unassigned: [String] = []
        for area in areas {
            if let floorId = area.floorId, !floorId.isEmpty {
                areasByFloor[floorId, default: []].append(area.areaId)
            } else {
                unassigned.append(area.areaId)
            }
        }
        self.floors = floors.map { Floor(id: $0.floorId, areas: areasByFloor[$0.floorId] ?? []) }
        self.areas = unassigned
    }
}
