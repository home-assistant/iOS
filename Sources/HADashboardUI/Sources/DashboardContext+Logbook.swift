import SwiftUI

extension DashboardContext {
    /// `nodeColor`: the colour of the state a row of the activity has, else its kind's.
    func logbookColor(of row: LogbookRow) -> Color {
        if let entityId = row.entityId, let state = row.state {
            if state == Domain.State.unavailable.rawValue {
                return FrontendColors.stateUnavailableColor.color
            }
            let attributes = states.entity(entityId)?.attributes.dictionary ?? [:]
            if let color = EntityStateColor.properties(entityId: entityId, state: state, attributes: attributes)?
                .lazy.compactMap({ FrontendColors(rawValue: $0)?.color }).first {
                return color
            }
            return FrontendColors.secondaryTextColor.color
        }
        switch row.category {
        case .automation: return FrontendColors.lightBlueColor.color
        case .integration: return FrontendColors.tealColor.color
        case .entity: return FrontendColors.secondaryTextColor.color
        }
    }

    /// A row's glyph: a robot or a script for a run, else its entity's icon.
    func logbookIcon(of row: LogbookRow) -> MaterialDesignIcons? {
        if row.category == .automation {
            return row.entityId.map(DashboardEntityState.domain(of:)) == Domain.script
                .rawValue ? .scriptTextIcon : .robotIcon
        }
        guard let entityId = row.entityId else {
            return nil
        }
        return presenter.icon(entityId: entityId, entity: states.entity(entityId))
    }
}
