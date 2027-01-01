import HADashboardUIKit
import SwiftUI

/// An app's changelog, from the version installed to the latest (the dialog of `_openChangelog`).
struct AppChangelogSheet: View {
    @Environment(\.dashboardAppsStrings) private var strings
    let changelog: String

    var body: some View {
        NavigationStack {
            ScrollView {
                HAMarkdownText(changelog)
                    .padding(DesignSystem.Spaces.two)
            }
            .navigationTitle(strings.dashboardChangelog)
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
    Color.clear.sheet(isPresented: .constant(true)) {
        AppChangelogSheet(changelog: DashboardAppsPreviewServer.changelog)
    }
}
