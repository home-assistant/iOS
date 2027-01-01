#if os(tvOS)
import HAKit
import SwiftUI

/// The colour of a stretch of an entity's history, as the frontend's `computeTimelineColor` picks it: a
/// state the theme colours takes that colour, one of a list of options the graph colour at its place in
/// it, and any other the next graph colour not yet given out.
struct TVTimelineColor {
    let theme: ResolvedTheme
    /// The graph colours given out, by state, in the order they were first seen on this graph.
    private var given: [String: Int] = [:]

    init(theme: ResolvedTheme) {
        self.theme = theme
    }

    mutating func color(forState state: String, of entity: HAEntity) -> Color {
        if let color = stateColor(state, of: entity) {
            return color
        }
        if let options = entity.attributes.dictionary["options"] as? [String],
           let index = options.firstIndex(of: state) {
            return theme.graphColor(index)
        }
        let index = given[state] ?? given.count
        given[state] = index
        return theme.graphColor(index)
    }

    private func stateColor(_ state: String, of entity: HAEntity) -> Color? {
        switch Domain.State(rawValue: state) {
        case .unavailable: return theme.color(of: "history-unavailable-color").map(Color.init)
        case .unknown: return theme.color(of: "history-unknown-color").map(Color.init)
        default: break
        }
        let properties = EntityStateColor.properties(
            entityId: entity.entityId,
            state: state,
            attributes: entity.attributes.dictionary
        ) ?? []
        return properties.lazy
            .compactMap { theme.color(of: $0.hasPrefix("--") ? String($0.dropFirst(2)) : $0) }
            .first
            .map(Color.init)
    }
}
#endif
