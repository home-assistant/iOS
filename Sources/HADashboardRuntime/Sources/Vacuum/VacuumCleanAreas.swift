import Foundation

/// The areas a vacuum can be sent to clean: the ones its segments were mapped to, laid out by
/// floor. The rules of the frontend's `ha-more-info-view-vacuum-clean-areas`.
public enum VacuumCleanAreas {
    /// The areas of one floor, or the ones on no floor.
    public struct Section: Equatable, Sendable, Identifiable {
        /// `nil` for the areas that are on no floor.
        public let floor: DashboardFloor?
        public let areas: [DashboardArea]

        public var id: String { floor?.floorId ?? "" }

        public init(floor: DashboardFloor?, areas: [DashboardArea]) {
            self.floor = floor
            self.areas = areas
        }
    }

    /// The areas a vacuum's segments are mapped to, as its entry in the entity registry keeps
    /// them: the keys of `options.vacuum.area_mapping`.
    public static func mappedAreaIds(inEntry entry: HADashboardValue?) -> Set<String> {
        Set(entry?["options"]?["vacuum"]?["area_mapping"]?.objectValue?.keys.map { $0 } ?? [])
    }

    /// The mapped areas the home still has, floor by floor in the home's own order, then the
    /// ones on no floor: `_getMappedSections`. A floor with no mapped area is left out.
    public static func sections(mappedAreaIds: Set<String>, hass: HomeAssistantSnapshot) -> [Section] {
        let mapped = hass.areas.filter { mappedAreaIds.contains($0.areaId) }
        let areasById = Dictionary(mapped.map { ($0.areaId, $0) }, uniquingKeysWith: { first, _ in first })
        let hierarchy = AreasFloorHierarchy(floors: hass.floors, areas: mapped)
        var sections = hierarchy.floors.compactMap { floor -> Section? in
            let areas = floor.areas.compactMap { areasById[$0] }
            return areas.isEmpty ? nil : Section(floor: hass.floor(floor.id), areas: areas)
        }
        let others = hierarchy.areas.compactMap { areasById[$0] }
        if !others.isEmpty {
            sections.append(Section(floor: nil, areas: others))
        }
        return sections
    }

    /// Whether the cog that opens the mapping is shown over the areas: to an administrator, for a
    /// vacuum with at least one mapped area the home still has.
    public static func hasMapping(mappedAreaIds: Set<String>, hass: HomeAssistantSnapshot) -> Bool {
        hass.areas.contains { mappedAreaIds.contains($0.areaId) }
    }

    /// Takes an area in or out of what is to be cleaned, keeping the order the areas were picked
    /// in: `_toggleArea`.
    public static func toggling(_ areaId: String, in selection: [String]) -> [String] {
        selection.contains(areaId) ? selection.filter { $0 != areaId } : selection + [areaId]
    }

    /// The action that sends a vacuum to clean areas, in the order they were picked.
    public static func call(entityId: String, areaIds: [String]) -> HADashboardServiceCall {
        HADashboardServiceCall(
            domain: Domain.vacuum.rawValue,
            service: Service.cleanArea.rawValue,
            target: ["entity_id": .string(entityId)],
            data: ["cleaning_area_id": HADashboardValue(areaIds)]
        )
    }
}
