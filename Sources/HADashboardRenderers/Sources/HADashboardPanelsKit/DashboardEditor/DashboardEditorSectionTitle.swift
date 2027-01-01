import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The title a section has from before headings were cards, edited as the heading it is drawn as. It
/// becomes that card once it is changed, as in the frontend.
struct DashboardEditorSectionTitle: View {
    @EnvironmentObject private var model: DashboardEditorModel

    /// The section's address.
    let path: DashboardConfigPath
    let title: HADashboardCard

    var body: some View {
        let titlePath = DashboardDocument.titlePath(ofSection: path)
        HACardEditFrame {
            model.perform(.edit, at: titlePath)
        } content: {
            DashboardCardPreview(card: title)
        } corner: {
            Menu {
                DashboardEditorMenuItems(actions: [.edit, .copy, .delete], path: titlePath)
            } label: {
                HAEditCornerLabel()
            }
            .accessibilityLabel(model.strings.moreOptions)
        }
    }
}

#Preview {
    DashboardEditorSectionTitle(
        path: DashboardConfigPath(string: "views/0/sections/0"),
        title: HADashboardParser.card(from: ["type": "heading", "heading": "Kitchen"])
    )
    .padding()
    .dashboardEditorPreview()
}
