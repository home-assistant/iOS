import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The only card of a view's header or footer (`hui-view-header`, `hui-view-footer`), or the button
/// that adds it.
struct DashboardEditorSlotCard: View {
    @EnvironmentObject private var model: DashboardEditorModel

    /// Where the card is.
    let path: DashboardConfigPath
    let place: DashboardEditPlace
    let addTitle: String
    let onAdd: () -> Void

    var body: some View {
        if let value = try? model.document.value(at: path), value != .null {
            DashboardEditorCard(
                item: DashboardDocumentItem(path: path, value: value),
                card: HADashboardParser.card(from: value),
                place: place
            )
        } else {
            HAAddCardButton(addTitle, showsTitle: true, action: onAdd)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

#Preview {
    DashboardEditorSlotCard(
        path: DashboardConfigPath(string: "views/0/footer/card"),
        place: .footer,
        addTitle: "Add footer"
    ) {}
        .padding()
        .dashboardEditorPreview()
}
