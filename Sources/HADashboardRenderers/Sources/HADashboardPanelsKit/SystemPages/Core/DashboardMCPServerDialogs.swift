import HADashboardUIKit
import SwiftUI

/// What the Model Context Protocol server's part asks and says over the page: its integration's
/// flow, whether to disable it, and what went wrong.
struct DashboardMCPServerDialogs<Host: DashboardSystemPagesHost>: ViewModifier {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    let host: Host
    @ObservedObject var model: DashboardMCPServerModel

    private var strings: SystemPagesCoreStrings {
        pagesStrings.core
    }

    func body(content: Content) -> some View {
        content
            .dashboardDataEntryFlow(host: host, start: $model.flow) { _ in
                Task {
                    await model.load()
                }
            }
            // `showConfirmationDialog` of `_disable`: destructive, with the frontend's words.
            .alert(strings.mcpDisableTitle, isPresented: $model.isAskingToDisable) {
                Button(strings.mcpDisable, role: .destructive) {
                    Task {
                        await model.disable(strings: strings)
                    }
                }
                Button(panelStrings.cancelLabel, role: .cancel) {}
            } message: {
                Text(strings.mcpDisableText)
            }
            // An alert of its own: a view shows one of the alerts attached to the same view.
            .background {
                Color.clear
                    .systemPagesFailureAlert($model.failure)
            }
    }
}

#Preview {
    let host = DashboardSystemPagesPreviewHost()
    let model = DashboardMCPServerModel(host: host)
    Button("Disable") {
        model.isAskingToDisable = true
    }
    .modifier(DashboardMCPServerDialogs(host: host, model: model))
}
