import HADashboardUIKit
import SwiftUI

/// What the link from a step to the run of the script or automation it started says
/// (`trace-child-link.ts`): the name of what ran, when the home has it.
@MainActor
enum DashboardTraceChildLink {
    /// The entity a run is of: the automation with the run's item as its `id`, or the script of
    /// that object id. `nil` when the home has neither.
    static func entityId(domain: AutomationsItemDomain, itemId: String, context: DashboardContext) -> String? {
        switch domain {
        case .script:
            let entityId = "script.\(itemId)"
            return context.states.entity(entityId) == nil ? nil : entityId
        case .automation:
            return context.states.snapshot.all.first { entity in
                entity.entityId.hasPrefix("automation.") && entity.attributes.dictionary["id"] as? String == itemId
            }?.entityId
        case .unknown:
            return nil
        }
    }

    static func title(
        of child: AutomationTraceID,
        context: DashboardContext,
        strings: AutomationsTraceStrings
    ) -> String {
        guard let entityId = entityId(domain: child.domain, itemId: child.itemId, context: context) else {
            return strings.pathViewChildTraceUnnamed
        }
        return strings.pathViewChildTrace(context.entityName(entityId))
    }
}
