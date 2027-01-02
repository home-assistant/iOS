import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// Says that the server does not have what was edited, and what can be done about it: try again when a
/// save failed, or choose between the two when somebody else changed the dashboard.
struct DashboardEditorSaveBanner: View {
    @EnvironmentObject private var model: DashboardEditorModel

    let state: DashboardEditSaveState

    var body: some View {
        switch state {
        case .saved, .saving:
            EmptyView()
        case let .failed(message):
            HAAlertView(title: model.strings.savingFailed, alertType: .error) {
                Text([message, model.strings.savingFailedExplanation].compactMap { $0 }.joined(separator: "\n"))
            } action: {
                Button(model.strings.retry) {
                    model.session.retry()
                }
                .buttonStyle(.haCompact(appearance: .plain))
            }
        case .changedElsewhere:
            HAAlertView(alertType: .warning) {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                    Text(model.strings.changedElsewhere)
                    HStack(spacing: DesignSystem.Spaces.one) {
                        button(model.strings.refresh) {
                            await model.session.discardEdits()
                        }
                        if model.session.hasUnsavedEdits {
                            button(model.strings.keepMine) {
                                await model.session.overwrite()
                            }
                        }
                    }
                }
            }
        }
    }

    private func button(_ title: String, action: @escaping () async -> Void) -> some View {
        Button(title) {
            Task {
                await action()
            }
        }
        .buttonStyle(.haCompact(appearance: .plain))
    }
}

#Preview {
    VStack {
        DashboardEditorSaveBanner(state: .failed("Unauthorized"))
        DashboardEditorSaveBanner(state: .changedElsewhere)
    }
    .padding()
    .dashboardEditorPreview()
}
