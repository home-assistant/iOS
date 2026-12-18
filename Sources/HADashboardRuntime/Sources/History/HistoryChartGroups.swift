import Foundation
import HAKit

/// How the history page splits the entities it shows between its charts, as the frontend's
/// `computeHistory` does: the ones that read a number share a line chart with the others in the
/// same unit and of the same device class, and the rest are rows of one timeline of states.
public struct HistoryChartGroups: Equatable, Sendable {
    /// A line chart: the entities that read a number in one unit, in the order they were chosen.
    public struct Line: Equatable, Sendable {
        public let unit: String?
        public let deviceClass: String?
        public let entityIds: [String]

        public init(unit: String?, deviceClass: String? = nil, entityIds: [String]) {
            self.unit = unit
            self.deviceClass = deviceClass
            self.entityIds = entityIds
        }
    }

    /// The line charts, in the order their first entity was chosen.
    public let lines: [Line]
    /// The entities drawn as bands of the states they went through.
    public let timeline: [String]

    init(lines: [Line], timeline: [String]) {
        self.lines = lines
        self.timeline = timeline
    }

    /// - Parameter entity: the entity of an identifier, `nil` for one the server no longer has,
    ///   which is drawn on the timeline.
    public init(entityIds: [String], entity: (String) -> HAEntity?) {
        struct Key: Hashable {
            let unit: String?
            let deviceClass: String?
        }
        var keys: [Key] = []
        var byKey: [Key: [String]] = [:]
        var timeline: [String] = []
        for entityId in entityIds {
            guard let found = entity(entityId), EntityHistoryRules.isNumeric(found) else {
                timeline.append(entityId)
                continue
            }
            let attributes = found.attributes.dictionary
            let key = Key(
                unit: attributes["unit_of_measurement"] as? String,
                deviceClass: attributes["device_class"] as? String
            )
            if byKey[key] == nil {
                keys.append(key)
            }
            byKey[key, default: []].append(entityId)
        }
        self.lines = keys.map { Line(unit: $0.unit, deviceClass: $0.deviceClass, entityIds: byKey[$0] ?? []) }
        self.timeline = timeline
    }
}
