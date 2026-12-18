import Foundation
import HAKit

/// What the map of the home shows, and where: the frontend's map panel (`ha-panel-map`) with its
/// `getEntityLocation`.
public enum MapRules {
    /// Everything with a place on the map: each zone, and each entity that says where it is and is
    /// not at home. A person stands in for the tracker it follows, which is then left out.
    public static func places(entities: some Sequence<HAEntity>, presenter: DashboardEntityPresenter) -> [MapPlace] {
        let entities = Array(entities)
        let byId = Dictionary(entities.map { ($0.entityId, $0) }, uniquingKeysWith: { first, _ in first })
        let personSources = Set(entities.compactMap { entity in
            Domain(entityId: entity.entityId) == .person ? entity.attributes.dictionary["source"] as? String : nil
        })
        var places: [MapPlace] = []
        for entity in entities {
            let attributes = entity.attributes.dictionary
            let name = presenter.name(entityId: entity.entityId, entity: entity)
            if Domain(entityId: entity.entityId) == .zone {
                guard let latitude = number(attributes["latitude"]),
                      let longitude = number(attributes["longitude"]) else {
                    continue
                }
                places.append(MapPlace(
                    entityId: entity.entityId,
                    kind: .zone,
                    name: name,
                    label: name,
                    latitude: latitude,
                    longitude: longitude,
                    radius: number(attributes["radius"]),
                    isPassive: attributes["passive"] as? Bool == true
                ))
                continue
            }
            guard entity.state != "home", !personSources.contains(entity.entityId),
                  let location = location(of: entity, states: byId) else {
                continue
            }
            places.append(MapPlace(
                entityId: entity.entityId,
                kind: .entity,
                name: name,
                label: label(for: name),
                latitude: location.latitude,
                longitude: location.longitude,
                radius: location.accuracy
            ))
        }
        return places.sorted { ($0.kind == .zone ? 0 : 1, $0.name) < ($1.kind == .zone ? 0 : 1, $1.name) }
    }

    /// Where an entity says it is, for its own details: its own coordinates only, at home or not,
    /// as the frontend's person details put it on a map. `nil` when it says none.
    public static func place(of entity: HAEntity, presenter: DashboardEntityPresenter) -> MapPlace? {
        let attributes = entity.attributes.dictionary
        guard let latitude = number(attributes["latitude"]), let longitude = number(attributes["longitude"]) else {
            return nil
        }
        let name = presenter.name(entityId: entity.entityId, entity: entity)
        return MapPlace(
            entityId: entity.entityId,
            kind: .entity,
            name: name,
            label: label(for: name),
            latitude: latitude,
            longitude: longitude,
            radius: number(attributes["gps_accuracy"])
        )
    }

    /// Where an entity is: its own coordinates, or for a person the first active zone it is in.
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

    /// What a marker says of a name: the first letters of its first two words, as the frontend's
    /// map writes a marker without a picture.
    public static func label(for name: String) -> String {
        let words = name.split(whereSeparator: \.isWhitespace)
        let letters = words.prefix(2).compactMap(\.first)
        return letters.isEmpty ? "?" : String(letters).uppercased()
    }

    private static func number(_ value: Any?) -> Double? {
        (value as? NSNumber)?.doubleValue
    }
}
