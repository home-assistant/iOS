import Foundation

/// Which side of the value its unit is on, the frontend's `UnitPosition`
/// (`src/common/entity/value_parts.ts`).
public enum UnitPosition: String, CaseIterable, Hashable, Sendable {
    /// `$5`, `€ 5`
    case before
    /// `5 €`, `5 %`
    case after
}
