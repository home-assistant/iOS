import HADashboardUIKit
import SwiftUI

/// The inspector's column: the editor of the block in focus, and over it those of the blocks
/// inside it that were opened from it.
struct DashboardAutomationColumnView<Editor: View>: View {
    @StateObject private var column = DashboardAutomationColumn()
    @ViewBuilder let editor: () -> Editor

    var body: some View {
        ZStack {
            screen(isOnTop: column.screens.isEmpty, editor())
            ForEach(column.screens) { screen in
                self.screen(isOnTop: screen.id == column.screens.last?.id, screen.editor())
            }
        }
        .environment(\.dashboardAutomationColumn, column)
    }

    /// The ones below stay, with what was scrolled and typed in them, out of sight and reach.
    private func screen(isOnTop: Bool, _ content: some View) -> some View {
        content
            .opacity(isOnTop ? 1 : 0)
            .allowsHitTesting(isOnTop)
            .accessibilityHidden(!isOnTop)
    }
}

#Preview {
    DashboardAutomationColumnView {
        DashboardAutomationElementEditor(
            host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
            kind: .trigger,
            value: .constant(["trigger": "state", "entity_id": ["person.bruno"], "to": "home"]),
            isReadOnly: false,
            onDelete: {},
            onClose: {}
        )
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
