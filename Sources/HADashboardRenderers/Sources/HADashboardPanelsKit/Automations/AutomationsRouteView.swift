import HADashboardUIKit
import SwiftUI

/// The page of an address of the automation, script, scene and blueprint sections of the server's
/// settings: all the app needs to draw one, pushed or in a sheet, under the system's bar.
///
/// The pages are administrators' only, as every page of the server's settings is: the host does
/// not lead anyone else here.
public struct AutomationsRouteView<Host: DashboardAutomationsHost>: View {
    @ObservedObject private var host: Host
    private let route: AutomationsRoute
    private let initialConfig: HADashboardValue?
    private let isPushed: Bool

    /// - Parameters:
    ///   - initialConfig: what a new automation, script or scene starts with, when it is made from
    ///     another (a duplicate, a blueprint): what the frontend keeps in memory between two pages,
    ///     and no address says.
    ///   - isPushed: whether the page is pushed on a stack. At the root of a sheet it is not, and an
    ///     editor draws its own way out, as it asks before what was changed is lost.
    public init(
        route: AutomationsRoute,
        host: Host,
        initialConfig: HADashboardValue? = nil,
        isPushed: Bool = true
    ) {
        self.route = route
        self.host = host
        self.initialConfig = initialConfig
        self.isPushed = isPushed
    }

    public var body: some View {
        Group {
            switch route {
            case let .automationEditor(id, isExpanded, add):
                DashboardAutomationEditorPage(
                    host: host,
                    source: id.map { .stored(id: $0) } ?? .new(initial: initialConfig, add: add),
                    isExpanded: isExpanded,
                    isPushed: isPushed
                )
            case let .automationShow(entityId):
                DashboardAutomationEditorPage(host: host, source: .readOnly(entityId: entityId))
            case let .automationTrace(id, runId):
                DashboardTracePage(host: host, domain: .automation, itemId: id, runId: runId)
            case let .scriptEditor(id, isExpanded, add):
                DashboardScriptEditorPage(
                    host: host,
                    source: id.map { .stored(id: $0) } ?? .new(initial: initialConfig, add: add),
                    isExpanded: isExpanded,
                    isPushed: isPushed
                )
            case let .scriptShow(entityId):
                DashboardScriptEditorPage(host: host, source: .readOnly(entityId: entityId))
            case let .scriptTrace(id, runId):
                DashboardTracePage(host: host, domain: .script, itemId: id, runId: runId)
            case let .sceneEditor(id):
                DashboardSceneEditorPage(host: host, sceneId: id, initialConfig: initialConfig, isPushed: isPushed)
            case .blueprints:
                DashboardBlueprintsPage(host: host)
            case let .blueprintImport(url):
                DashboardBlueprintsPage(host: host, opensImport: true, importURL: url)
            case let .blueprintEditor(path):
                DashboardBlueprintEditorPage(host: host, path: path)
            }
        }
        .modifier(host.surroundings())
    }
}

#Preview {
    NavigationStack {
        AutomationsRouteView(
            route: .automationEditor(id: "1700000000001"),
            host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context)
        )
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
