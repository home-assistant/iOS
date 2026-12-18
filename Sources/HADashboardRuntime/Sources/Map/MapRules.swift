import Foundation
import HAKit

/// What the map dashboard shows, and where: the frontend's map card with `show_all` in the map
/// strategy's panel view, with its `getEntityLocation` and `entity-map-colors`.
public enum MapRules {
    /// Every zone, and every entity that says where it is: the map card's `_getAllEntities`.
    /// What the registry hides is left out, and so is a tracker a person stands for.
    ///
    /// - Parameter includesPassiveZones: the map dashboard leaves passive zones out
    ///   (`renderPassive` is off in a panel view).
    public static func places(
        entities: some Sequence<HAEntity>,
        presenter: DashboardEntityPresenter,
        hiddenEntityIds: Set<String> = [],
        includesPassiveZones: Bool = false
    ) -> [MapPlace] {
        let entities = Array(entities)
        let byId = Dictionary(entities.map { ($0.entityId, $0) }, uniquingKeysWith: { first, _ in first })
        let personSources = Set(entities.compactMap { entity in
            Domain(entityId: entity.entityId) == .person ? entity.attributes.dictionary["source"] as? String : nil
        })
        var places: [MapPlace] = []
        for entity in entities where !hiddenEntityIds.contains(entity.entityId) {
            let attributes = entity.attributes.dictionary
            let name = presenter.name(entityId: entity.entityId, entity: entity)
            if Domain(entityId: entity.entityId) == .zone {
                let isPassive = attributes["passive"] as? Bool == true
                guard includesPassiveZones || !isPassive, let latitude = number(attributes["latitude"]),
                      let longitude = number(attributes["longitude"]) else {
                    continue
                }
                places.append(MapPlace(
                    entityId: entity.entityId,
                    kind: .zone,
                    name: name,
                    label: initials(of: name, count: 2),
                    latitude: latitude,
                    longitude: longitude,
                    radius: number(attributes["radius"]),
                    isPassive: isPassive,
                    color: zoneColor(entity.entityId, isPassive: isPassive),
                    icon: attributes["icon"] as? String
                ))
                continue
            }
            guard !personSources.contains(entity.entityId), let location = location(of: entity, states: byId) else {
                continue
            }
            places.append(MapPlace(
                entityId: entity.entityId,
                kind: .entity,
                name: name,
                label: initials(of: name, count: 3),
                latitude: location.latitude,
                longitude: location.longitude,
                radius: location.accuracy,
                color: .palette(paletteIndex(of: entity.entityId))
            ))
        }
        return places
    }

    /// Where an entity says it is, for its own details: its own coordinates or, for a person, the
    /// zone it is in, as the frontend's person details put it on a map. `nil` when it says none.
    public static func place(of entity: HAEntity, presenter: DashboardEntityPresenter) -> MapPlace? {
        place(of: entity, presenter: presenter, states: [:])
    }

    /// The same, with the states the zones a person is in are read from.
    public static func place(
        of entity: HAEntity,
        presenter: DashboardEntityPresenter,
        states: [String: HAEntity]
    ) -> MapPlace? {
        guard let location = location(of: entity, states: states) else {
            return nil
        }
        let name = presenter.name(entityId: entity.entityId, entity: entity)
        return MapPlace(
            entityId: entity.entityId,
            kind: .entity,
            name: name,
            label: initials(of: name, count: 3),
            latitude: location.latitude,
            longitude: location.longitude,
            radius: location.accuracy,
            color: .palette(paletteIndex(of: entity.entityId))
        )
    }

    /// `getEntityLocation`: an entity's own coordinates, or for a person the first active zone it
    /// is in.
    static func location(
        of entity: HAEntity,
        states: [String: HAEntity]
    ) -> (latitude: Double, longitude: Double, accuracy: Double?)? {
        let attributes = entity.attributes.dictionary
        if let latitude = number(attributes["latitude"]), let longitude = number(attributes["longitude"]) {
            return (latitude, longitude, number(attributes["gps_accuracy"]))
        }
        guard Domain(entityId: entity.entityId) == .person, let zones = attributes["in_zones"] as? [String] else {
            return nil
        }
        for zoneId in zones {
            guard let zone = states[zoneId]?.attributes.dictionary, zone["passive"] as? Bool != true,
                  let latitude = number(zone["latitude"]), let longitude = number(zone["longitude"]) else {
                continue
            }
            return (latitude, longitude, nil)
        }
        return nil
    }

    /// What a marker says of a name: the first character of each word, as many as `count`
    /// (three on an entity's pin, two on a zone).
    public static func initials(of name: String, count: Int) -> String {
        let letters = name.split(separator: " ").compactMap(\.first).prefix(count)
        return letters.isEmpty ? "?" : String(letters)
    }

    /// `zoneColor`: the home zone in the primary colour, a passive one in the secondary text
    /// colour, any other as an entity.
    public static func zoneColor(_ entityId: String, isPassive: Bool) -> MapPlace.Color {
        if entityId == homeZone {
            return .primary
        }
        return isPassive ? .secondaryText : .palette(paletteIndex(of: entityId))
    }

    /// `entityMapColor` for an entity the registry does not order: `hashIndex`, a djb2 hash of
    /// its id, on the palette of 54.
    public static func paletteIndex(of entityId: String) -> Int {
        var hash: Int64 = 5381
        for unit in entityId.utf16 {
            hash = (hash * 33 + Int64(unit)) % 2_147_483_647
        }
        return Int(hash % 54) + 1
    }

    public static let homeZone = "zone.home"

    static func number(_ value: Any?) -> Double? {
        (value as? NSNumber)?.doubleValue
    }
}
