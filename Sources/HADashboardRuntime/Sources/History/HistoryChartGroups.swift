import Foundation
import HAKit

/// How the history page splits the entities it shows between its charts, as the frontend's
/// `computeHistory` does: the ones that read a number share a line chart with the others in the
/// same unit, and the rest are rows of one timeline of states.
public struct HistoryChartGroups: Equatable, Sendable {
    /// A line chart: the entities that read a number in one unit, in the order they were chosen.
    public struct Line: Equatable, Sendable {
        public let unit: String?
        public let entityIds: [String]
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
        var units: [String?] = []
        var byUnit: [String?: [String]] = [:]
        var timeline: [String] = []
        for entityId in entityIds {
            guard let found = entity(entityId), EntityHistoryRules.isNumeric(found) else {
                timeline.append(entityId)
                continue
            }
            let unit = found.attributes.dictionary["unit_of_measurement"] as? String
            if byUnit[unit] == nil {
                units.append(unit)
            }
            byUnit[unit, default: []].append(entityId)
        }
        self.lines = units.map { Line(unit: $0, entityIds: byUnit[$0] ?? []) }
        self.timeline = timeline
    }
}
