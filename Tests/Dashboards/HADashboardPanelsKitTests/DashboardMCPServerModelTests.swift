import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

/// The Model Context Protocol server's part of the AI page: read, set up, enabled and removed.
@MainActor
struct DashboardMCPServerModelTests {
    /// A server that answers by what the call is, and the integration's flow from a list of steps.
    private final class Server {
        var answers: [String: HADashboardValue] = [
            "get_config": ["version": "2026.12.3"],
            "llm/api/list": ["apis": [["id": "assist", "name": "Assist"]]],
        ]
        var refusals: Set<String> = []
        var steps: [HADashboardValue] = []
        var asked: [String] = []
        var flows: [DataEntryFlowServerRequest] = []

        init(entry: HADashboardValue? = nil) {
            answers["config_entries/get"] = .array(entry.map { [$0] } ?? [])
        }

        func send(_ request: SystemPagesServerRequest) -> Result<HADashboardValue, SystemPagesServerError> {
            let key = request.call.key
            asked.append(key)
            if refusals.contains(key) {
                return .failure(SystemPagesServerError(code: "error", message: "No"))
            }
            return .success(answers[key] ?? .null)
        }

        func sendFlow(_ request: DataEntryFlowServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
            flows.append(request)
            return steps.isEmpty ? .failure(DashboardPanelError(message: "No")) : .success(steps.removeFirst())
        }

        @MainActor func model() -> DashboardMCPServerModel {
            DashboardMCPServerModel(send: { self.send($0) }, sendFlow: { self.sendFlow($0) })
        }
    }

    private static func entry(disabledBy: HADashboardValue = .null) -> HADashboardValue {
        .object([
            "entry_id": "e1", "domain": "mcp_server", "title": "Assist", "state": "loaded",
            "disabled_by": disabledBy,
        ])
    }

    private static let form: HADashboardValue = [
        "type": "form", "flow_id": "f1", "handler": "mcp_server", "step_id": "user", "data_schema": [],
    ]
    private static let created: HADashboardValue = [
        "type": "create_entry", "flow_id": "f1", "handler": "mcp_server", "title": "Assist",
    ]
    private let strings = SystemPagesCoreStrings()

    @Test func anEnabledServerShowsItsAPIs() async {
        let model = Server(entry: Self.entry()).model()
        await model.load()
        #expect(model.enabledEntry?.entryId == "e1")
        #expect(model.apis == [MCPServerAPI(id: "assist", name: "Assist")])
        #expect(model.version == "2026.12.3")
        model.configure()
        #expect(model.flow == .options(entryId: "e1", domain: "mcp_server"))
    }

    @Test func withoutAnEntryTheAPIsAreNotAskedFor() async {
        let server = Server()
        let model = server.model()
        await model.load()
        #expect(model.enabledEntry == nil)
        #expect(!server.asked.contains("llm/api/list"))
        model.configure()
        #expect(model.flow == nil)
        await model.disable(strings: strings)
        #expect(!server.asked.contains { $0.hasPrefix("DELETE") })
    }

    @Test(arguments: ["config_entries/get", "llm/api/list"])
    func whatCannotBeReadIsSaid(refused: String) async {
        let server = Server(entry: Self.entry())
        server.refusals = [refused]
        let model = server.model()
        await model.load()
        guard case let .failed(message) = model.state else {
            Issue.record("The card should say that it could not be read")
            return
        }
        #expect(message == "No")
        #expect(model.enabledEntry == nil)
    }

    @Test func enablingConfirmsTheFlow() async {
        let server = Server()
        let model = server.model()
        await model.load()
        server.steps = [Self.form, Self.created]
        server.answers["config_entries/get"] = .array([Self.entry()])
        await model.enable(strings: strings)
        #expect(server.flows == [
            .create(type: .configFlow, body: ["handler": "mcp_server"]),
            .submit(type: .configFlow, flowId: "f1", data: [:]),
        ])
        #expect(model.enabledEntry != nil)
        #expect(model.flow == nil)
        #expect(model.failure == nil)
        #expect(!model.isEnabling)
    }

    @Test func aFlowThatAsksMoreIsShown() async {
        let server = Server()
        let model = server.model()
        await model.load()
        server.steps = [Self.form, Self.form]
        await model.enable(strings: strings)
        #expect(model.flow == .resume(type: .configFlow, flowId: "f1", handler: "mcp_server"))
    }

    @Test(arguments: [[], [form], [.null]])
    func aFlowThatFailsIsSaid(steps: [HADashboardValue]) async {
        let server = Server()
        let model = server.model()
        await model.load()
        server.steps = steps
        await model.enable(strings: strings)
        #expect(model.failure?.hasPrefix(strings.mcpEnableError) == true)
        #expect(model.enabledEntry == nil)
    }

    @Test(arguments: [true, false])
    func aDisabledEntryIsEnabled(needsRestart: Bool) async {
        let server = Server(entry: Self.entry(disabledBy: "user"))
        let model = server.model()
        await model.load()
        #expect(model.enabledEntry == nil)
        server.answers["config_entries/disable"] = ["require_restart": .bool(needsRestart)]
        server.answers["config_entries/get"] = .array([Self.entry()])
        await model.enable(strings: strings)
        #expect(server.flows.isEmpty)
        #expect(model.enabledEntry != nil)
        #expect(model.failure == (needsRestart ? strings.mcpEnableRestart : nil))
    }

    @Test func anEntryThatCannotBeEnabledIsSaid() async {
        let server = Server(entry: Self.entry(disabledBy: "user"))
        server.refusals = ["config_entries/disable"]
        let model = server.model()
        await model.load()
        await model.enable(strings: strings)
        #expect(model.failure == "\(strings.mcpEnableEntryError)\nNo")
    }

    @Test func disablingDeletesTheEntry() async {
        let server = Server(entry: Self.entry())
        let model = server.model()
        await model.load()
        await model.disable(strings: strings)
        #expect(server.asked.last == "DELETE /api/config/config_entries/entry/e1")
        #expect(model.enabledEntry == nil)
        #expect(model.apis.isEmpty)
    }

    @Test func aRefusedDisableKeepsTheEntry() async {
        let server = Server(entry: Self.entry())
        server.refusals = ["DELETE /api/config/config_entries/entry/e1"]
        let model = server.model()
        await model.load()
        await model.disable(strings: strings)
        #expect(model.failure == "\(strings.mcpDisableError)\nNo")
        #expect(model.enabledEntry != nil)
    }
}
