import HADashboardUIKit
import SwiftUI

/// An entity as the settings' pages list it beside a device or an area: its icon, its name and
/// its state, which the row follows as it changes. A tap opens its details, over the page, as the
/// frontend's state rows do.
struct DashboardEntityStateRow: View {
    @EnvironmentObject private var context: DashboardContext
    let entityId: String
    /// The name to give it when it has no state to take one from.
    var fallbackName: String?

    var body: some View {
        DashboardEntityStateRowContent(entity: context.states.observable(for: entityId), fallbackName: fallbackName)
    }
}

#Preview {
    List {
        DashboardEntityStateRow(entityId: "light.ceiling")
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
