import HADashboardUIKit
import SwiftUI

/// The server's actions to pick one from (`ha-service-picker`), in a sheet: searchable by id, name
/// and description.
struct DashboardActionPicker: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    let actions: [ServerAction]
    let onPick: (ServerAction) -> Void
    @State private var search = ""

    var body: some View {
        let shown = actions.filter { action in
            search.isEmpty || action.id.localizedCaseInsensitiveContains(search)
                || action.name?.localizedCaseInsensitiveContains(search) == true
                || action.description?.localizedCaseInsensitiveContains(search) == true
        }
        NavigationStack {
            List(shown) { action in
                Button {
                    onPick(action)
                } label: {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(action.name ?? action.id)
                            .haTextStyle(.primary)
                        Text(action.id)
                            .haFont(.footnote.monospaced())
                            .haTextStyle(.secondary)
                    }
                }
            }
            .listStyle(.plain)
            .searchable(text: $search, placement: .navigationBarDrawer(displayMode: .always))
            .navigationTitle(panelStrings.system.actionsAction)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                }
            }
        }
        .haSoftTopEdge()
    }
}

#Preview {
    DashboardActionPicker(
        actions: [ServerAction(domain: "light", service: "turn_on", name: "Turn on")],
        onPick: { _ in }
    )
}
