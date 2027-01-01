import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// The button that creates a section, which asks which (`hui-dialog-create-section`). A card dropped on
/// it gets a section of its own.
struct DashboardEditorCreateSection: View {
    @EnvironmentObject private var model: DashboardEditorModel

    let viewIndex: Int

    var body: some View {
        HAAddCardButton(model.strings.createSection, icon: .viewGridPlusIcon, showsTitle: true) {
            model.sheet = .createSection(viewIndex: viewIndex)
        }
        .dashboardMoveDestination { dropped in
            model.drop(dropped, on: .newSection(view: .view(viewIndex)))
        }
    }
}

#Preview {
    DashboardEditorCreateSection(viewIndex: 0)
        .fixedSize(horizontal: false, vertical: true)
        .padding()
        .dashboardEditorPreview()
}
