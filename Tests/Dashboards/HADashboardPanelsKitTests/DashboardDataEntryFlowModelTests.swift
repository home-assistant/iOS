import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

/// How a flow is driven: started with its words, answered, refused, followed into the flow it
/// hands over to, and stopped when left before it is done.
@MainActor
struct DashboardDataEntryFlowModelTests {
    /// A server that answers from a list of steps, and remembers what it was asked.
    private final class Server {
        var requests: [DataEntryFlowServerRequest] = []
        var steps: [HADashboardValue]
        var refusal: String?

        /// The requests that stopped a flow.
        var stops: [DataEntryFlowServerRequest] {
            requests.filter { if case .delete = $0 { true } else { false } }
        }

        init(_ steps: [HADashboardValue]) {
            self.steps = steps
        }

        func send(_ request: DataEntryFlowServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
            requests.append(request)
            switch request {
            case .translations:
                return .success(["resources": ["component.demo.config.step.user.title": "Demo"]])
            case .delete:
                return .success(.null)
            case .submit where refusal != nil:
                return .failure(DashboardPanelError(message: refusal))
            default:
                return steps.isEmpty ? .failure(DashboardPanelError(message: nil)) : .success(steps.removeFirst())
            }
        }
    }

    private static let form: HADashboardValue = [
        "type": "form", "flow_id": "f1", "handler": "demo", "step_id": "user",
        "data_schema": [["name": "host", "type": "string", "required": true],
                        ["name": "port", "type": "integer", "default": 80]],
    ]

    @Test func aFlowStartsWithItsFormFilledInAndItsWords() async {
        let server = Server([Self.form])
        let model = DashboardDataEntryFlowModel(start: .config(handler: "demo"), send: server.send)
        await model.begin()
        #expect(model.step?.stepId == "user")
        #expect(model.data == ["host": "", "port": 80])
        #expect(model.words.title(of: model.step!) == "Demo")
        #expect(server.requests.contains(.create(type: .configFlow, body: ["handler": "demo"])))
        #expect(server.requests.contains(.translations(category: .config, integrations: ["demo"])))
    }

    @Test func aFormWithAnEmptyRequiredFieldIsNotSent() async {
        let server = Server([Self.form, ["type": "create_entry", "flow_id": "f1", "handler": "demo"]])
        let model = DashboardDataEntryFlowModel(start: .config(handler: "demo"), send: server.send)
        await model.begin()
        await model.submit()
        #expect(model.missingFields == ["host"])
        #expect(!server.requests.contains { if case .submit = $0 { true } else { false } })

        model.data["host"] = "10.0.0.2"
        await model.submit()
        #expect(server.requests.last == .submit(
            type: .configFlow,
            flowId: "f1",
            data: ["host": "10.0.0.2", "port": 80]
        ))
        #expect(model.isDone)
    }

    @Test func aRefusedAnswerKeepsTheFormAndSaysWhy() async {
        let server = Server([Self.form])
        server.refusal = "Invalid host"
        let model = DashboardDataEntryFlowModel(start: .config(handler: "demo"), send: server.send)
        await model.begin()
        model.data["host"] = "x"
        await model.submit()
        #expect(model.sendError == "Invalid host")
        #expect(model.step?.type == .form)
        #expect(model.data["host"] == "x")
    }

    @Test func aMenuSendsTheOptionPicked() async {
        let server = Server([
            ["type": "menu", "flow_id": "m", "handler": "demo", "step_id": "pick", "menu_options": ["a", "b"]],
            Self.form,
        ])
        let model = DashboardDataEntryFlowModel(start: .config(handler: "demo"), send: server.send)
        await model.begin()
        await model.choose("b")
        #expect(server.requests.last == .submit(type: .configFlow, flowId: "m", data: ["next_step_id": "b"]))
        #expect(model.step?.type == .form)
    }

    @Test func aFlowThatHandsOverIsFollowed() async {
        let server = Server([
            ["type": "create_entry", "flow_id": "f1", "handler": "demo", "next_flow": ["config_subentries_flow", "s1"]],
            ["type": "form", "flow_id": "s1", "handler": "demo", "step_id": "user"],
        ])
        let model = DashboardDataEntryFlowModel(start: .config(handler: "demo"), send: server.send)
        await model.begin()
        #expect(server.requests.contains(.fetch(type: .configSubentriesFlow, flowId: "s1")))
        #expect(model.start == .resume(type: .configSubentriesFlow, flowId: "s1", handler: "demo"))
        #expect(model.step?.flowId == "s1")
    }

    @Test func leavingBeforeTheEndStopsTheFlowButNotOnceItIsDone() async {
        let server = Server([Self.form])
        let model = DashboardDataEntryFlowModel(start: .options(entryId: "e1", domain: "demo"), send: server.send)
        await model.begin()
        await model.leave()
        #expect(server.requests.last == .delete(type: .optionsFlow, flowId: "f1"))

        let done = Server([["type": "abort", "flow_id": "f2", "handler": "demo", "reason": "x"]])
        let finished = DashboardDataEntryFlowModel(start: .config(handler: "demo"), send: done.send)
        await finished.begin()
        await finished.leave()
        #expect(!done.requests.contains(.delete(type: .configFlow, flowId: "f2")))
    }

    @Test func aFlowThatWasAlreadyThereIsLeftForLater() async {
        let server = Server([Self.form])
        let model = DashboardDataEntryFlowModel(
            start: .resume(type: .configFlow, flowId: "f1", handler: "demo"),
            send: server.send
        )
        await model.begin()
        #expect(model.step?.flowId == "f1")
        await model.leave()
        #expect(!server.requests.contains(.delete(type: .configFlow, flowId: "f1")))
    }

    /// The stack's back button and a swipe on the sheet close nothing: the page is just gone.
    @Test func aPageThatGoesAwayStopsItsFlowOnce() async {
        let server = Server([Self.form])
        var model: DashboardDataEntryFlowModel? = DashboardDataEntryFlowModel(
            start: .config(handler: "demo"),
            send: server.send
        )
        await model?.begin()
        #expect(model?.step?.flowId == "f1")
        model = nil
        await Self.settle()
        #expect(server.stops == [.delete(type: .configFlow, flowId: "f1")])
    }

    @Test func aPageThatGoesAwayStopsNothingMoreOnceLeftOrDone() async {
        let left = Server([Self.form])
        var model: DashboardDataEntryFlowModel? = DashboardDataEntryFlowModel(
            start: .config(handler: "demo"),
            send: left.send
        )
        await model?.begin()
        await model?.leave()
        model = nil
        await Self.settle()
        #expect(left.stops == [.delete(type: .configFlow, flowId: "f1")])

        let done = Server([["type": "create_entry", "flow_id": "f1", "handler": "demo"]])
        model = DashboardDataEntryFlowModel(start: .config(handler: "demo"), send: done.send)
        await model?.begin()
        #expect(model?.isDone == true)
        model = nil
        await Self.settle()
        #expect(done.stops.isEmpty)
    }

    /// Lets the tasks already started on the main actor run.
    private static func settle() async {
        for _ in 0 ..< 20 {
            await Task.yield()
        }
    }

    @Test func onlyThisFlowsEventsRefreshIt() async {
        let server = Server([Self.form, Self.form])
        let model = DashboardDataEntryFlowModel(start: .config(handler: "demo"), send: server.send)
        await model.begin()
        #expect(model.isAbout(["data": ["flow_id": "f1", "handler": "demo"]]))
        #expect(!model.isAbout(["data": ["flow_id": "other"]]))
        await model.refresh()
        #expect(server.requests.last == .fetch(type: .configFlow, flowId: "f1"))
    }

    @Test func aRefusedStartIsSaid() async {
        let server = Server([])
        let model = DashboardDataEntryFlowModel(start: .config(handler: "demo"), send: server.send)
        await model.begin()
        #expect(model.phase == .failed(nil))
    }
}
