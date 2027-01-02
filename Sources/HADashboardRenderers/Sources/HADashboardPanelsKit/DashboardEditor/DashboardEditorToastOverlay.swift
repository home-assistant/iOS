import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// What was just done, over the bottom of the dashboard for a moment, with "Undo" where it can be.
struct DashboardEditorToastOverlay: View {
    @EnvironmentObject private var model: DashboardEditorModel

    var body: some View {
        Group {
            if let toast = model.toast {
                HAToast(
                    toast.message,
                    actionTitle: toast.offersUndo ? model.strings.undo : nil,
                    action: toast.offersUndo ? { model.undo() } : nil
                )
                .padding(DesignSystem.Spaces.two)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .animation(.default, value: model.toast)
        .task(id: model.toast?.id) {
            guard let toast = model.toast else {
                return
            }
            try? await Task.sleep(for: .seconds(DashboardEditorToast.duration))
            if !Task.isCancelled, model.toast == toast {
                model.toast = nil
            }
        }
    }
}

#Preview {
    let model = DashboardEditorDemoFixtures.model()
    model.toast = DashboardEditorToast(message: "Card cut to clipboard", offersUndo: true)
    return DashboardEditorToastOverlay()
        .dashboardEditorPreview(model)
}
