import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// Each page of the automation, script and scene editors the snapshot tests draw, on the fixture
/// host, in a stack as the app pushes it, once it has read what it shows.
enum DashboardAutomationsSnapshotPage: String, CaseIterable {
    case automationEditor
    case automationInspector
    case automationColumn
    case automationNew
    case automationBlueprint
    case automationReadOnly
    case automationMissing
    case automationInSheet
    case scriptEditor
    case sceneEditor
    case sceneNew
    case sceneInSheet
    case triggerState
    case triggerPlatform
    case triggerUnknown
    case conditionTime
    case actionService
    case actionChoose
    case actionRepeat
    case renameSheet
    case modeSheet
    case trace
    case traceFinished
    case traceTimeline
    case traceLogbook
    case traceConfig
    case createSheet
    case blueprints
    case blueprintImport
    case blueprint

    @MainActor
    @ViewBuilder
    func view() -> some View {
        let host = DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context)
        let config = DashboardEditorPreviewFixtures.morningLights
        Group {
            switch self {
            case .automationEditor:
                stack(AutomationsRouteView(route: .automationEditor(id: "1700000000001"), host: host))
            case .automationInspector:
                stack(DashboardConfigEditorView(
                    host: host,
                    kind: .automation,
                    source: .stored(id: "1700000000001"),
                    focus: Self.focus
                ))
            case .automationColumn:
                // The renderer leaves an inspector's column out of the page above.
                DashboardAutomationColumnView {
                    DashboardAutomationElementEditor(
                        host: host,
                        kind: .trigger,
                        value: .constant(config["triggers"]?.arrayValue?[1] ?? .null),
                        isReadOnly: false,
                        onDelete: {},
                        onClose: {}
                    )
                }
            case .automationNew:
                stack(AutomationsRouteView(route: .automationEditor(id: nil), host: host))
            case .automationBlueprint:
                stack(AutomationsRouteView(route: .automationEditor(id: "1700000000003"), host: host))
            case .automationReadOnly:
                stack(AutomationsRouteView(route: .automationShow(entityId: "automation.leave_home"), host: host))
            case .automationMissing:
                stack(AutomationsRouteView(route: .automationEditor(id: "missing"), host: host))
            case .automationInSheet:
                stack(AutomationsRouteView(
                    route: .automationEditor(id: "1700000000001"),
                    host: host,
                    isPushed: false
                ))
            case .scriptEditor:
                stack(AutomationsRouteView(route: .scriptEditor(id: "goodnight"), host: host))
            case .sceneEditor:
                stack(AutomationsRouteView(route: .sceneEditor(id: "1700000000010"), host: host))
            case .sceneNew:
                stack(AutomationsRouteView(route: .sceneEditor(id: nil), host: host))
            case .sceneInSheet:
                stack(AutomationsRouteView(route: .sceneEditor(id: "1700000000010"), host: host, isPushed: false))
            case .triggerState:
                element(host, .trigger, config["triggers"]?.arrayValue?[1])
            case .triggerPlatform:
                element(host, .trigger, config["triggers"]?.arrayValue?[2])
            case .triggerUnknown:
                element(host, .trigger, ["trigger": "made_up", "anything": ["nested": [1, 2], "text": "00:05:00"]])
            case .conditionTime:
                element(host, .condition, config["conditions"]?.arrayValue?[0])
            case .actionService:
                element(host, .action, config["actions"]?.arrayValue?[0])
            case .actionChoose:
                element(host, .action, config["actions"]?.arrayValue?[2])
            case .actionRepeat:
                element(host, .action, ["repeat": ["count": 3, "sequence": [["delay": "00:00:05"]]]])
            case .renameSheet:
                DashboardAutomationRenameSheet(
                    config: AutomationEditorConfig(kind: .script, value: DashboardEditorPreviewFixtures.goodNight),
                    defaultName: "New script",
                    confirmTitle: "Rename",
                    onConfirm: { _, _, _ in }
                )
            case .trace:
                stack(AutomationsRouteView(route: .automationTrace(id: "1700000000001"), host: host))
            case .traceFinished:
                stack(AutomationsRouteView(
                    route: .automationTrace(id: "1700000000001", runId: DashboardTracePreviewFixtures.finishedRunId),
                    host: host
                ))
            case .traceTimeline:
                trace(host, .timeline)
            case .traceLogbook:
                trace(host, .logbook)
            case .traceConfig:
                trace(host, .config)
            case .createSheet:
                DashboardAutomationCreateSheet(host: host, domain: .automation) { _ in }
            case .blueprints:
                stack(AutomationsRouteView(route: .blueprints, host: host))
            case .blueprintImport:
                DashboardBlueprintImportSheet(
                    host: host,
                    url: "https://github.com/home-assistant/core/blob/dev/homeassistant/components/automation/"
                        + "blueprints/motion_light.yaml",
                    onImported: {}
                )
            case .blueprint:
                stack(AutomationsRouteView(
                    route: .blueprintEditor(path: "homeassistant/motion_light.yaml"),
                    host: host
                ))
            case .modeSheet:
                DashboardAutomationModeSheet(
                    config: AutomationEditorConfig(kind: .automation, value: ["mode": "queued", "max": 5]),
                    onConfirm: { _, _ in }
                )
            }
        }
        .environmentObject(host.context)
    }

    /// The pages that the system's look of the editors (`DashboardAutomationEditorStyle.platform`)
    /// draws in its own way.
    static let platformPages: [Self] = [
        .automationEditor, .automationInspector, .automationColumn, .automationNew, .automationBlueprint,
        .automationReadOnly, .automationMissing, .scriptEditor, .sceneEditor, .sceneNew, .triggerState,
        .triggerPlatform, .triggerUnknown, .conditionTime, .actionService, .actionChoose, .actionRepeat, .renameSheet,
        .modeSheet,
    ]

    private static var focus: DashboardAutomationFocus {
        var focus = DashboardAutomationFocus()
        focus.open(1, in: "triggers")
        return focus
    }

    @MainActor
    private func stack(_ page: some View) -> some View {
        NavigationStack {
            page
        }
    }

    @MainActor
    private func trace(_ host: DashboardPanelsPreviewHost, _ tab: AutomationTraceTab) -> some View {
        NavigationStack {
            DashboardTracePage(
                host: host,
                domain: .automation,
                itemId: "1700000000001",
                runId: DashboardTracePreviewFixtures.finishedRunId,
                tab: tab
            )
        }
    }

    @MainActor
    private func element(
        _ host: DashboardPanelsPreviewHost,
        _ kind: AutomationElementKind,
        _ value: HADashboardValue?
    ) -> some View {
        NavigationStack {
            DashboardAutomationElementEditor(
                host: host,
                kind: kind,
                value: .constant(value ?? .null),
                isReadOnly: false,
                onDelete: {}
            )
        }
    }

    /// How much of the page is drawn: a phone's screen, or all of a long page.
    var size: CGSize {
        switch self {
        case .automationInspector:
            PanelSnapshotRenderer.tablet
        case .automationEditor, .sceneEditor, .actionChoose, .scriptEditor, .trace, .traceFinished:
            CGSize(width: PanelSnapshotRenderer.phone.width, height: 1500)
        case .triggerState, .actionService, .automationBlueprint:
            CGSize(width: PanelSnapshotRenderer.phone.width, height: 1200)
        default:
            PanelSnapshotRenderer.phone
        }
    }
}
