import Foundation

public extension LovelaceCondition {
    /// Whether the condition holds: a port of the frontend's `checkConditionsMet` for one condition.
    func isMet(in context: LovelaceConditionContext) -> Bool {
        switch self {
        case let .state(entity, attribute, state, stateNot):
            return Self.checkState(
                entity: entity ?? context.entityId,
                attribute: attribute,
                state: state,
                stateNot: stateNot,
                context: context
            )
        case let .numericState(entity, attribute, above, below):
            guard let entityId = entity ?? context.entityId else {
                return false
            }
            let text = attribute.map { context.attribute(entityId, $0) } ?? context.state(entityId)
            guard let text, let value = Double(text) else {
                return false
            }
            return (above.map { value > $0 } ?? true) && (below.map { value < $0 } ?? true)
        case let .screen(mediaQuery):
            guard let mediaQuery, let width = context.screenWidth else {
                return false
            }
            return LovelaceMediaQuery(mediaQuery).matches(width: width)
        case let .viewColumns(lower, upper):
            guard let columns = context.viewColumns else {
                return true
            }
            return (lower.map { columns >= $0 } ?? true) && (upper.map { columns <= $0 } ?? true)
        case let .user(ids):
            guard let userId = context.userId else {
                return false
            }
            return ids.contains(userId)
        case let .and(conditions):
            return conditions.areMet(in: context)
        case let .or(conditions):
            return conditions.isEmpty || conditions.contains { $0.isMet(in: context) }
        case let .not(conditions):
            return !conditions.contains { $0.isMet(in: context) }
        case .unknown:
            return false
        }
    }

    private static let unknownState = "unknown"

    private static func checkState(
        entity: String?,
        attribute: String?,
        state: [String]?,
        stateNot: [String]?,
        context: LovelaceConditionContext
    ) -> Bool {
        let current: String
        if let entity, let entityState = context.state(entity) {
            if let attribute {
                current = context.attribute(entity, attribute) ?? unknownState
            } else {
                current = entityState
            }
        } else {
            current = unknownState
        }
        // A value may name another entity, whose state is then what is compared against.
        func expanded(_ values: [String]) -> [String] {
            values + values.compactMap { $0.contains(".") ? context.state($0) : nil }
        }
        if let state {
            return expanded(state).contains(current)
        }
        if let stateNot {
            return !expanded(stateNot).contains(current)
        }
        // Neither `state` nor `state_not`: an incomplete condition never holds.
        return false
    }
}

public extension [LovelaceCondition] {
    /// Whether every condition holds, which is how a `visibility` list reads. An empty list holds.
    func areMet(in context: LovelaceConditionContext) -> Bool {
        allSatisfy { $0.isMet(in: context) }
    }
}
