import HADashboardUIKit
import SwiftUI

/// Creates an automation or a script from the page that lists them: the sheet that asks what to
/// start from, then the editor of a new one once the sheet is gone, over the whole screen when the
/// host shows it there (``SwiftUICore/EnvironmentValues/dashboardAutomationEditor``), else pushed.
struct DashboardAutomationCreation<Host: DashboardPanelsHost>: ViewModifier {
    @Environment(\.dashboardConfigDestination) private var destination
    @Environment(\.dashboardAutomationEditor) private var openEditor
    @ObservedObject var host: Host
    let kind: ConfigAutomationKind
    @Binding var isPresented: Bool
    /// Whether something was chosen in the sheet, and the blueprint when it was one.
    @State private var hasChosen = false
    @State private var blueprint: Blueprint?
    /// The editor to push.
    @State private var editor: AnyView?
    @State private var showsEditor = false

    func body(content: Content) -> some View {
        content
            .sheet(isPresented: $isPresented) {
                showEditor()
            } content: {
                DashboardAutomationCreateSheet(host: host, domain: kind == .script ? .script : .automation) {
                    blueprint = $0
                    hasChosen = true
                }
                .modifier(host.surroundings())
            }
            .navigationDestination(isPresented: $showsEditor) {
                editor
            }
            .onChange(of: showsEditor) { isShown in
                if !isShown {
                    editor = nil
                }
            }
    }

    private var route: AutomationsRoute {
        kind == .script ? .scriptEditor(id: nil) : .automationEditor(id: nil)
    }

    private func showEditor() {
        guard hasChosen else {
            return
        }
        hasChosen = false
        if let openEditor {
            openEditor(route, initialConfig: blueprint?.newItemConfig)
        } else {
            editor = page(for: blueprint)
            showsEditor = editor != nil
        }
        blueprint = nil
    }

    /// The editor of a new one: at its address when it starts from scratch, else with the
    /// blueprint, which no address says.
    private func page(for blueprint: Blueprint?) -> AnyView? {
        guard let blueprint, let host = host as? any DashboardAutomationsHost else {
            return destination(route.address)
        }
        return Self.editor(route, host: host, blueprint: blueprint)
    }

    private static func editor(
        _ route: AutomationsRoute,
        host: some DashboardAutomationsHost,
        blueprint: Blueprint
    ) -> AnyView {
        AnyView(AutomationsRouteView(
            route: route,
            host: host,
            initialConfig: blueprint.newItemConfig
        ))
    }
}

#Preview {
    NavigationStack {
        Text(verbatim: "")
            .modifier(DashboardAutomationCreation(
                host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
                kind: .automation,
                isPresented: .constant(true)
            ))
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
