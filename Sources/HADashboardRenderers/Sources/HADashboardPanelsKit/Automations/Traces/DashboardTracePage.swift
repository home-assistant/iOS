import HADashboardUIKit
import SwiftUI

/// The traces of an automation or a script (`ha-automation-trace`, `ha-script-trace`): the runs
/// the server remembers, to pick one from, and for the run picked its steps' details, its
/// timeline, what the logbook says it did, the configuration it ran on and, for one made from a
/// blueprint, its blueprint's inputs.
///
/// The frontend picks a step on a graph of the run. There is no graph here: a step is picked from
/// a list of the steps the graph would draw, or from the timeline.
public struct DashboardTracePage<Host: DashboardAutomationsHost>: View {
    @Environment(\.dashboardAutomationsStrings) private var strings
    @Environment(\.dashboardAutomationEditor) private var openEditor
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var host: Host
    @StateObject private var model: DashboardTraceModel
    private let initialRunId: String?
    @State private var tab: String? = AutomationTraceTab.details.rawValue
    @State private var now = Date()
    @State private var showsEditor = false
    /// The run of a script or automation a step started, to open.
    @State private var child: AutomationTraceID?

    /// - Parameters:
    ///   - itemId: the automation's `id`, or the script's object id.
    ///   - runId: the run to open on, the latest when `nil`.
    public init(host: Host, domain: AutomationsItemDomain, itemId: String, runId: String? = nil) {
        self.host = host
        self.initialRunId = runId
        _model = StateObject(wrappedValue: DashboardTraceModel(
            domain: domain,
            itemId: itemId,
            ask: { request in await host.automations(request) },
            readLogbook: { interval in await host.logbook(of: [], in: interval) },
            entityId: {
                DashboardTraceChildLink.entityId(domain: domain, itemId: itemId, context: host.context)
            }
        ))
    }

    /// A page driven by a model of the caller's, for previews and tests.
    init(host: Host, model: DashboardTraceModel) {
        self.host = host
        self.initialRunId = nil
        _model = StateObject(wrappedValue: model)
    }

    /// A page that opens on another of its tabs, for previews and tests.
    init(host: Host, domain: AutomationsItemDomain, itemId: String, runId: String?, tab: AutomationTraceTab) {
        self.init(host: host, domain: domain, itemId: itemId, runId: runId)
        _tab = State(initialValue: tab.rawValue)
    }

    private var entityId: String? {
        DashboardTraceChildLink.entityId(domain: model.domain, itemId: model.itemId, context: context)
    }

    private var editorRoute: AutomationsRoute? {
        switch model.domain {
        case .automation: entityId == nil ? nil : .automationEditor(id: model.itemId)
        case .script: .scriptEditor(id: model.itemId)
        case .unknown: nil
        }
    }

    public var body: some View {
        VStack(spacing: 0) {
            if let runs = model.runs, !runs.isEmpty {
                DashboardTraceRunPicker(
                    runs: runs,
                    runId: model.runId,
                    canPickOlder: model.canPickOlder,
                    canPickNewer: model.canPickNewer,
                    onPickOlder: { Task { await model.pickOlder() } },
                    onPickNewer: { Task { await model.pickNewer() } },
                    onPick: { runId in Task { await model.pick(runId: runId) } }
                )
            }
            content
        }
        .navigationTitle(entityId.map(context.entityName) ?? model.itemId)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                menu
            }
        }
        .navigationDestination(isPresented: $showsEditor) {
            if let editorRoute {
                AutomationsRouteView(route: editorRoute, host: host)
            }
        }
        .navigationDestination(isPresented: Binding(get: { child != nil }, set: {
            if !$0 {
                child = nil
            }
        })) {
            if let route = child?.route {
                AutomationsRouteView(route: route, host: host)
            }
        }
        .alert(
            strings.traces.traceNoLongerAvailable,
            isPresented: $model.showsNoLongerAvailable
        ) {
            Button(strings.blueprints.ok) {}
        }
        .task {
            await model.load(runId: initialRunId)
            now = Date()
            await DashboardAutomationWordsLoader.load(from: host, config: model.trace?.config)
        }
    }

    private var menu: some View {
        Menu {
            Button {
                if let entityId {
                    context.perform(.moreInfo(entityId: entityId))
                }
            } label: {
                Label(strings.traces.showInfo, systemSymbol: .infoCircle)
            }
            .disabled(entityId == nil)
            if let editorRoute {
                Button {
                    if let openEditor {
                        openEditor(editorRoute)
                    } else {
                        showsEditor = true
                    }
                } label: {
                    Label(strings.traces.edit(model.domain), systemSymbol: .pencil)
                }
            }
            Divider()
            Button {
                Task {
                    await model.refresh()
                    now = Date()
                }
            } label: {
                Label(strings.traces.refresh, systemSymbol: .arrowClockwise)
            }
        } label: {
            Label(strings.traces.menu, systemSymbol: .ellipsisCircle)
        }
    }

    @ViewBuilder
    private var content: some View {
        if let runs = model.runs {
            if runs.isEmpty {
                HAEmptyStateView(icon: .transitConnectionIcon, description: strings.traces.noTracesFound) {}
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let trace = model.trace {
                panes(trace)
            } else if model.isTraceMissing {
                HAAlertView(alertType: .warning) {
                    Text(strings.traces.traceNoLongerAvailable)
                } action: {
                    Button(strings.traces.refresh) {
                        Task { await model.refreshAfterMissingTrace() }
                    }
                }
                .padding(DesignSystem.Spaces.two)
                .frame(maxHeight: .infinity, alignment: .top)
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        } else if model.hasFailed {
            HAEmptyStateView(icon: .alertCircleOutlineIcon, description: strings.traces.loadFailed) {}
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private func panes(_ trace: AutomationTrace) -> some View {
        let tabs = AutomationTraceTab.tabs(hasBlueprint: trace.blueprintInputs != nil)
        let shown = AutomationTraceTab(tab).self
        return VStack(spacing: 0) {
            HATabGroup(
                tabs: tabs.map { HATabItem(id: $0.rawValue, name: strings.traces.tab($0, domain: model.domain)) },
                selection: $tab
            )
            ScrollView {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                    switch tabs.contains(shown) ? shown : .details {
                    case .details, .unknown:
                        details(trace)
                    case .timeline:
                        DashboardTraceTimelineView(
                            entries: timeline(trace),
                            domain: model.domain,
                            selectedPath: model.selectedPath,
                            pickablePaths: Set(trace.nodePaths),
                            onPick: { model.selectedPath = $0 },
                            onOpenChild: { child = $0 }
                        )
                        .padding(-DesignSystem.Spaces.two)
                    case .logbook:
                        DashboardTraceLogbookView(entries: model.logbook ?? [], domain: model.domain, now: now)
                    case .config:
                        HACodeText(DashboardTraceYAML.text(trace.config))
                    case .blueprint:
                        HACodeText(DashboardTraceYAML.text(trace.blueprintInputs ?? ""))
                    }
                }
                .padding(DesignSystem.Spaces.two)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .refreshable {
                await model.refresh()
                now = Date()
            }
        }
    }

    @ViewBuilder
    private func details(_ trace: AutomationTrace) -> some View {
        let steps = trace.nodePaths
        if steps.isEmpty {
            Text(strings.traces.pathChoose)
        } else {
            HASelect(
                label: strings.traces.step,
                options: steps.map { HASelectOption(id: $0, title: stepTitle($0, in: trace)) },
                selection: Binding(
                    get: { model.selectedPath ?? steps.first ?? "" },
                    set: { model.selectedPath = $0 }
                )
            )
            if let path = model.selectedPath ?? steps.first {
                DashboardTraceStepDetailsView(
                    trace: trace,
                    path: path,
                    logbook: model.logbook ?? [],
                    now: now,
                    onOpenChild: { child = $0 }
                )
                // A step's tabs open on its configuration again.
                .id(path)
            }
        }
    }

    private var describer: AutomationElementDescriber {
        context.automationDescriber(strings.elements)
    }

    /// What a step is called where one is picked: its alias, what the editors call it, or its
    /// option's number.
    private func stepTitle(_ path: String, in trace: AutomationTrace) -> String {
        let parts = path.components(separatedBy: "/")
        guard let config = trace.data(at: path) else {
            return path
        }
        if let alias = config["alias"]?.stringValue, !alias.isEmpty {
            return alias
        }
        if AutomationTraceStepDetails.isChooseOption(parts) {
            return strings.traces.chooseOption(parts.last ?? "")
        }
        return describer.describe(config, kind: AutomationTracePath.kind(of: path))
    }

    private func timeline(_ trace: AutomationTrace) -> [AutomationTraceTimelineEntry] {
        let presenter = context.presenter
        let describer = describer
        let elapsed = DateComponentsFormatter()
        elapsed.unitsStyle = .full
        elapsed.maximumUnitCount = 1
        elapsed.allowedUnits = [.day, .hour, .minute, .second]
        var calendar = Calendar.current
        calendar.locale = presenter.language
        elapsed.calendar = calendar
        return AutomationTraceTimeline(
            strings: strings.traces,
            describe: { describer.describe($0, kind: $1) },
            formatTime: presenter.dateTimeWithSecondsText,
            formatElapsed: { from, to in elapsed.string(from: abs(to.timeIntervalSince(from))) ?? "" }
        ).entries(for: trace, logbook: model.logbook ?? [])
    }
}

#Preview {
    NavigationStack {
        DashboardTracePage(
            host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
            domain: .automation,
            itemId: "1700000000001"
        )
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
