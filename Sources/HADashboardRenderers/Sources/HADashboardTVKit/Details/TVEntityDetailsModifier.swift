#if os(tvOS)
import SwiftUI

/// Opens an entity's details over a page that is itself open over the dashboard. Asking the host for them,
/// as a card does, would only show them once that page is closed.
struct TVEntityDetailsModifier: ViewModifier {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme

    @Binding var entityId: String?

    func body(content: Content) -> some View {
        content.fullScreenCover(isPresented: Binding(get: { entityId != nil }, set: { isShown in
            if !isShown {
                entityId = nil
            }
        })) {
            if let entityId {
                TVEntityDetailsView(entity: context.states.observable(for: entityId), theme: theme)
                    .environmentObject(context)
            }
        }
    }
}

extension View {
    func entityDetails(of entityId: Binding<String?>) -> some View {
        modifier(TVEntityDetailsModifier(entityId: entityId))
    }
}
#endif
