import HADashboardUIKit
import HAKit
import SwiftUI

/// The rows of an automation's, script's or scene's page that lead to its editor and its traces,
/// by their address (`/config/automation/edit/<id>`, `/config/automation/trace/<id>`): the host
/// shows the editor over the whole screen or pushes it, pushes the traces, and says of a page it
/// does not draw that it has no native version.
struct DashboardAutomationEditorLinks<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardAutomationsStrings) private var strings
    @ObservedObject var host: Host
    let entity: HAEntity

    private var editor: AutomationsRoute? {
        AutomationsRoute.editor(entityId: entity.entityId, configId: entity.attributes["id"] as? String)
    }

    /// The traces of an automation with an id, or of a script.
    private var traces: AutomationsRoute? {
        switch editor {
        case let .automationEditor(id?, _, _): .automationTrace(id: id)
        case let .scriptEditor(id?, _, _): .scriptTrace(id: id)
        default: nil
        }
    }

    var body: some View {
        if editor != nil || traces != nil {
            Section {
                if let editor {
                    DashboardConfigNavigationRow(path: editor.address, title: strings.editor.edit, icon: .pencilIcon) {
                        host.presentUnavailable(strings.editor.edit)
                    }
                }
                if let traces {
                    DashboardConfigNavigationRow(
                        path: traces.address,
                        title: strings.editor.showTrace,
                        icon: .transitConnectionIcon
                    ) {
                        host.presentUnavailable(strings.editor.showTrace)
                    }
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        List {
            if let entity = DashboardConfigPreviewFixtures.context.states.entity("automation.morning_lights") {
                DashboardAutomationEditorLinks(
                    host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
                    entity: entity
                )
            }
        }
    }
}
