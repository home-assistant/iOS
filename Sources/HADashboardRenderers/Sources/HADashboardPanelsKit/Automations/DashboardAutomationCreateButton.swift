import HADashboardUIKit
import SwiftUI

/// The button of the automations, scripts and scenes pages that creates one (the frontend's
/// "Create automation"): it leads to the editor of a new one, by its address
/// (`/config/automation/edit/new`), which the host shows over the whole screen or pushes when it
/// draws it. An automation or a script can start from a blueprint, which the page asks first
/// (``DashboardAutomationCreation``).
struct DashboardAutomationCreateButton<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardAutomationsStrings) private var strings
    @Environment(\.dashboardConfigDestination) private var destination
    @Environment(\.dashboardAutomationEditor) private var openEditor
    @ObservedObject var host: Host
    let kind: ConfigAutomationKind
    /// Asks what to start from.
    let onCreate: () -> Void

    private var route: AutomationsRoute {
        switch kind {
        case .automation: .automationEditor(id: nil)
        case .script: .scriptEditor(id: nil)
        case .scene: .sceneEditor(id: nil)
        }
    }

    private var title: String {
        switch kind {
        case .automation: strings.editor.createAutomation
        case .script: strings.editor.createScript
        case .scene: strings.editor.createScene
        }
    }

    var body: some View {
        if let page = destination(route.address) {
            if kind != .scene {
                Button(action: onCreate) {
                    Label(title, systemSymbol: .plus)
                }
            } else if let openEditor {
                Button {
                    openEditor(route)
                } label: {
                    Label(title, systemSymbol: .plus)
                }
            } else {
                NavigationLink {
                    page
                } label: {
                    Label(title, systemSymbol: .plus)
                }
            }
        } else {
            Button {
                host.presentUnavailable(title)
            } label: {
                Label(title, systemSymbol: .plus)
            }
        }
    }
}

#Preview {
    NavigationStack {
        Text(verbatim: "")
            .toolbar {
                DashboardAutomationCreateButton(
                    host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
                    kind: .automation
                ) {}
            }
    }
}
