import HAKit
import SwiftUI

/// The colour of a stretch of an entity's history: the frontend's `computeTimelineColor`.
///
/// A state the theme colours takes that colour; one of a fixed list of options takes the chart
/// colour at its place in the list; any other takes the next chart colour not yet given out, and
/// keeps it for as long as the app runs, so the same words are the same colour in every chart.
enum HistoryTimelineColor {
    static func color(forState state: String, of entity: HAEntity) -> Color {
        if let color = stateColor(forState: state, of: entity) {
            return color.color
        }
        return .haGraph(graphIndex(forState: state, of: entity))
    }

    /// The frontend's variable the stretch is painted with, where a theme sets no graph colours of its own.
    static func variable(forState state: String, of entity: HAEntity) -> FrontendColors {
        stateColor(forState: state, of: entity)
            ?? FrontendColors(rawValue: "--color-\(graphIndex(forState: state, of: entity) % 54 + 1)")
            ?? .color1
    }

    /// The place among the graph colours of a state the theme has no colour for.
    private static func graphIndex(forState state: String, of entity: HAEntity) -> Int {
        optionIndex(forState: state, of: entity) ?? Palette.shared.index(forState: state)
    }

    /// `computeTimelineStateColor`.
    private static func stateColor(forState state: String, of entity: HAEntity) -> FrontendColors? {
        switch Domain.State(rawValue: state) {
        case .unavailable: return .historyUnavailableColor
        case .unknown: return .historyUnknownColor
        default: break
        }
        let domain = Domain(entityId: entity.entityId)
        let attributes = entity.attributes.dictionary
        // The name of a zone would take the colour of being home, as every zone would: only a
        // colour the theme gives that very state colours it.
        let isZone = (domain == .person || domain == .deviceTracker) && PresenceState(rawValue: state) == nil
        let properties = isZone
            ? nil
            : EntityStateColor.properties(entityId: entity.entityId, state: state, attributes: attributes)
        guard let properties else {
            let slug = state.slugified
            let deviceClass = attributes["device_class"] as? String
            return [
                deviceClass.map { "--state-\(entity.domain)-\($0)-\(slug)-color" },
                "--state-\(entity.domain)-\(slug)-color",
            ]
            .compactMap { $0 }.lazy.compactMap { FrontendColors(rawValue: $0) }.first
        }
        return properties.lazy.compactMap { FrontendColors(rawValue: $0) }.first
    }

    /// `computeTimelineEnumColor`: the state's place among the states the entity can take.
    private static func optionIndex(forState state: String, of entity: HAEntity) -> Int? {
        let domain = Domain(entityId: entity.entityId)
        let attributes = entity.attributes.dictionary
        let options: [String]
        if domain == .assistSatellite {
            options = AssistSatelliteState.allCases.map(\.rawValue)
        } else if domain == .select || domain == .inputSelect
            || (domain == .sensor && attributes["device_class"] as? String == DeviceClass.enum.rawValue) {
            options = attributes["options"] as? [String] ?? []
        } else {
            options = []
        }
        return options.firstIndex(of: state)
    }

    /// The chart colours given to states nothing else colours, in the order they were first seen:
    /// the frontend's `stateColorMap`.
    private final class Palette: @unchecked Sendable {
        static let shared = Palette()

        private let lock = NSLock()
        private var indexes: [String: Int] = [:]

        func index(forState state: String) -> Int {
            lock.lock()
            defer { lock.unlock() }
            if let index = indexes[state] {
                return index
            }
            let index = indexes.count
            indexes[state] = index
            return index
        }
    }
}
