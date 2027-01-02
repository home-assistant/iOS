import Foundation
import HADashboardUIKit

/// What a traces page shows and does, without drawing it: the runs of an automation or script,
/// the run picked with its steps and what the logbook says of it, and the step whose details are
/// read. The loading of `ha-automation-trace` and `ha-script-trace`.
@MainActor
final class DashboardTraceModel: ObservableObject {
    let domain: AutomationsItemDomain
    let itemId: String
    /// The runs, newest first; `nil` until they are read.
    @Published private(set) var runs: [AutomationTraceSummary]?
    /// Whether the runs could not be read.
    @Published private(set) var hasFailed = false
    @Published private(set) var runId: String?
    /// The run picked, once read.
    @Published private(set) var trace: AutomationTrace?
    /// Whether the run picked is gone from the server, which keeps only the last few.
    @Published private(set) var isTraceMissing = false
    /// What the logbook says the run did, oldest first; `nil` until it is read.
    @Published private(set) var logbook: [HADashboardValue]?
    /// The path of the step whose details are read.
    @Published var selectedPath: String?
    /// Whether to say that the run asked for is no longer there.
    @Published var showsNoLongerAvailable = false

    private let ask: (AutomationsServerRequest) async -> Result<HADashboardValue, DashboardPanelError>
    private let readLogbook: (DateInterval) async -> [HADashboardValue]?
    private let entityId: () -> String?
    /// The latest reading of a run, so that an answer for a run picked before is dropped.
    private var traceRequest = 0

    /// - Parameters:
    ///   - runId: the run to open on, the latest when `nil`.
    ///   - ask: the server's answer to a request.
    ///   - readLogbook: what happened over a stretch, anywhere; `nil` when it could not be read.
    ///   - entityId: the automation's or script's entity, when the home has it.
    init(
        domain: AutomationsItemDomain,
        itemId: String,
        runId: String? = nil,
        ask: @escaping (AutomationsServerRequest) async -> Result<HADashboardValue, DashboardPanelError>,
        readLogbook: @escaping (DateInterval) async -> [HADashboardValue]? = { _ in [] },
        entityId: @escaping () -> String? = { nil }
    ) {
        self.domain = domain
        self.itemId = itemId
        self.runId = runId
        self.ask = ask
        self.readLogbook = readLogbook
        self.entityId = entityId
    }

    /// The run picked, among the runs listed.
    var run: AutomationTraceSummary? {
        runs?.first { $0.runId == runId }
    }

    var canPickOlder: Bool {
        guard let runs, let last = runs.last else {
            return false
        }
        return last.runId != runId
    }

    var canPickNewer: Bool {
        guard let runs, let first = runs.first else {
            return false
        }
        return first.runId != runId
    }

    /// Reads the runs, and the one picked: the one asked for, else the one already picked when it
    /// is still there, else the newest.
    func load(runId requested: String? = nil) async {
        switch await ask(.traces(domain: domain, itemId: itemId)) {
        case let .success(value):
            hasFailed = false
            let runs = AutomationTraceSummary.list(from: value)
            self.runs = runs
            var picked = requested ?? runId
            if let wanted = picked, !runs.contains(where: { $0.runId == wanted }) {
                picked = nil
                selectedPath = nil
                showsNoLongerAvailable = true
            }
            await pick(runId: picked ?? runs.first?.runId, keepsSelection: picked != nil && picked == runId)
        case .failure:
            hasFailed = runs == nil
        }
    }

    func pickOlder() async {
        guard let runs, let index = runs.firstIndex(where: { $0.runId == runId }), index + 1 < runs.count else {
            return
        }
        await pick(runId: runs[index + 1].runId)
    }

    func pickNewer() async {
        guard let runs, let index = runs.firstIndex(where: { $0.runId == runId }), index > 0 else {
            return
        }
        await pick(runId: runs[index - 1].runId)
    }

    /// Picks a run and reads it, with what the logbook says of it.
    func pick(runId newRunId: String?, keepsSelection: Bool = false) async {
        let isSameRun = newRunId == runId && trace != nil
        runId = newRunId
        if !keepsSelection {
            selectedPath = nil
        }
        // The same run is only read again while it runs, as the frontend's refresh does.
        if isSameRun, trace?.summary.state != .running {
            return
        }
        guard let newRunId else {
            trace = nil
            logbook = nil
            isTraceMissing = false
            return
        }
        traceRequest += 1
        let request = traceRequest
        if !isSameRun {
            trace = nil
            logbook = nil
        }
        isTraceMissing = false
        let answer = await ask(.trace(domain: domain, itemId: itemId, runId: newRunId))
        guard request == traceRequest else {
            return
        }
        guard case let .success(value) = answer, let read = AutomationTrace(value) else {
            trace = nil
            isTraceMissing = true
            return
        }
        let entries = await readLogbook(AutomationTraceLogbook.interval(of: read.summary)) ?? []
        guard request == traceRequest else {
            return
        }
        logbook = AutomationTraceLogbook.entries(of: read, entityId: entityId(), in: entries)
        trace = read
        // The graph of the frontend opens on its first node: the trigger, or the first step.
        if selectedPath == nil || !read.nodePaths.contains(selectedPath ?? "") {
            selectedPath = read.nodePaths.first
        }
    }

    /// Reads the runs again, and the run picked when it was still going.
    func refresh() async {
        await load()
    }

    /// Lets go of a run that is gone and opens on the newest.
    func refreshAfterMissingTrace() async {
        runs = nil
        runId = nil
        selectedPath = nil
        trace = nil
        isTraceMissing = false
        await load()
    }
}
