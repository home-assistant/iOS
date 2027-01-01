import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// What every dialog of the dashboard editor has: a bar that closes it, asking first when something in
/// it was changed, and what the fields of its forms find around them.
struct DashboardEditorDialog<Content: View>: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var editing: DashboardConfigEditing
    @State private var asksToLeave = false
    @State private var sources = DashboardSelectorSources()

    private let isChanged: Bool
    private let content: Content

    /// - Parameter isChanged: whether closing it would lose something.
    init(editing: DashboardConfigEditing, isChanged: Bool, @ViewBuilder content: () -> Content) {
        self.editing = editing
        self.isChanged = isChanged
        self.content = content()
    }

    var body: some View {
        NavigationStack {
            content
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        CloseButton {
                            if isChanged {
                                asksToLeave = true
                            } else {
                                dismiss()
                            }
                        }
                    }
                }
        }
        .haSoftTopEdge()
        .environment(\.dashboardSelectorViews, .dashboardConfig)
        .environment(\.dashboardSelectorSources, sources)
        .task {
            sources = await editing.services.selectorSources()
        }
        .environmentObject(editing)
        .interactiveDismissDisabled(isChanged)
        .alert(editing.strings.unsavedChanges, isPresented: $asksToLeave) {
            Button(editing.strings.leave, role: .destructive) {
                dismiss()
            }
            Button(editing.strings.stay, role: .cancel) {}
        } message: {
            Text(editing.strings.confirmCancel)
        }
    }
}

#Preview {
    let host = DashboardEditorDemoFixtures.host()
    DashboardEditorDialog(
        editing: DashboardConfigEditing(
            root: DashboardConfigPreviewCards.tile,
            strings: DashboardEditorStrings(),
            clipboard: DashboardClipboard(),
            services: DashboardConfigServices(host: host)
        ),
        isChanged: true
    ) {
        Text("Tile")
            .navigationTitle("Tile card configuration")
            .navigationBarTitleDisplayMode(.inline)
    }
}
