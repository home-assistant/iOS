import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

/// The steps of a flow as pages: what is pushed, what stays in place, and what going back and answering
/// again asks of a server that only goes forward.
@MainActor
struct DashboardDataEntryFlowPagesTests {
    /// A server that runs the same flow each time it is started, and remembers what it was asked. Each
    /// start has an id of its own: `f1`, `f2`…
    private final class Server {
        private(set) var requests: [DataEntryFlowServerRequest] = []
        /// The steps of a flow, by how many answers it was given.
        var steps: [HADashboardValue]
        private var flows = 0
        private var answers = 0
        /// Called before an answer is taken.
        var onSubmit: () async -> Void = {}
        /// Called before a step is read.
        var onFetch: () -> Void = {}
        /// Called before a flow is started, and before one is stopped.
        var onCreate: () -> Void = {}
        var onDelete: () -> Void = {}

        init(_ steps: [HADashboardValue]) {
            self.steps = steps
        }

        /// Answers with the first step again.
        func restart() {
            answers = 0
        }

        /// What was asked besides words, in short.
        var log: [String] {
            requests.compactMap { request in
                switch request {
                case .create: "start"
                case let .submit(_, flowId, data):
                    "\(flowId): \(data["next_step_id"]?.stringValue ?? data["value"]?.stringValue ?? "-")"
                case let .delete(_, flowId): "stop \(flowId)"
                case let .fetch(_, flowId): "read \(flowId)"
                default: nil
                }
            }
        }

        func send(_ request: DataEntryFlowServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
            requests.append(request)
            switch request {
            case .create:
                flows += 1
                answers = 0
                onCreate()
            case .submit:
                answers += 1
                await onSubmit()
            case .fetch:
                onFetch()
            case .delete:
                onDelete()
                return .success(.null)
            default:
                return .success(["resources": [:]])
            }
            guard steps.indices.contains(answers) else {
                return .failure(DashboardPanelError(message: "No such step"))
            }
            return .success(
                HADashboardValue.object(["flow_id": .string("f\(max(flows, 1))")])
                    .merging(steps[answers].objectValue ?? [:])
            )
        }
    }

    private static func form(_ step: String) -> HADashboardValue {
        [
            "type": "form", "handler": "demo", "step_id": .string(step),
            "data_schema": [["name": "value", "type": "string", "required": true]],
        ]
    }

    private static let menu: HADashboardValue = [
        "type": "menu", "handler": "demo", "step_id": "pick", "menu_options": ["a", "b"],
    ]
    private static let working: HADashboardValue = ["type": "progress", "handler": "demo", "step_id": "pairing"]
    private static let done: HADashboardValue = ["type": "create_entry", "handler": "demo"]

    private func model(
        _ server: Server,
        start: DataEntryFlowStart = .config(handler: "demo")
    ) async -> DashboardDataEntryFlowModel {
        let model = DashboardDataEntryFlowModel(start: start, send: server.send)
        await model.begin()
        return model
    }

    private func submit(_ value: String, in model: DashboardDataEntryFlowModel) async {
        model.data["value"] = .string(value)
        await model.submit()
    }

    private func steps(of model: DashboardDataEntryFlowModel) -> [String?] {
        model.pages.map { $0.step?.stepId ?? $0.step?.type.rawValue }
    }

    @Test func eachStepIsAPageOverTheOneBefore() async {
        let server = Server([Self.menu, Self.form("user"), Self.form("code"), Self.done])
        let model = await model(server)
        #expect(steps(of: model) == ["pick"])
        #expect(!model.canGoBack(from: 0))

        await model.choose("b")
        await submit("me", in: model)
        #expect(steps(of: model) == ["pick", "user", "code"])
        // What was filled in stays with its page.
        #expect(model.page(at: 1).data == ["value": "me"])
        #expect(model.data == ["value": ""])
        #expect(model.canGoBack(from: 1))
        #expect(model.canGoBack(from: 2))

        await submit("1234", in: model)
        #expect(steps(of: model) == ["pick", "user", "code", "create_entry"])
        // What is made is not unmade.
        #expect(!model.canGoBack(from: 3))
        model.goBack(to: 3)
        #expect(model.pages.count == 4)
    }

    /// The page is there again once the one over it is gone, which starts nothing.
    @Test func aFlowBeginsOnce() async {
        let server = Server([Self.form("user")])
        let model = await model(server)
        await model.begin()
        #expect(server.log == ["start"])
    }

    @Test func theSameStepAgainStaysInPlaceWithWhatWasFilledIn() async {
        let refused = Self.form("user").merging(["errors": ["base": "cannot_connect"]])
        let server = Server([Self.form("user"), refused])
        let model = await model(server)
        await submit("me", in: model)
        #expect(steps(of: model) == ["user"])
        #expect(model.step?.errors == ["base": "cannot_connect"])
        #expect(model.data == ["value": "me"])
    }

    /// What says that the server is busy gives its place to what comes of it, and is not done again.
    @Test func aStepTheServerWorksOnGivesItsPlaceToTheNext() async {
        let server = Server([Self.form("user"), Self.working])
        let model = await model(server)
        await submit("me", in: model)
        #expect(steps(of: model) == ["user", "pairing"])
        // Nor is it gone back from meanwhile: asking the server how it goes takes the flow on.
        #expect(!model.canGoBack(from: 1))
        model.goBack(to: 1)
        #expect(model.pages.count == 2)

        server.steps[1] = Self.form("name")
        await model.refresh()
        #expect(steps(of: model) == ["user", "name"])
        #expect(!model.canGoBack(from: 1))
    }

    // MARK: Going back

    @Test func goingBackAsksNothingUntilTheStepIsAnsweredAgain() async {
        let server = Server([Self.form("user"), Self.form("code"), Self.done])
        let model = await model(server)
        await submit("me", in: model)
        model.goBack(to: 1)
        #expect(steps(of: model) == ["user"])
        #expect(model.data == ["value": "me"])
        // The page that slides away is still drawn.
        #expect(model.page(at: 1).step?.stepId == "code")
        await model.refresh()
        #expect(server.log == ["start", "f1: me"])

        await submit("you", in: model)
        // The old flow is stopped before another is started.
        #expect(server.log == ["start", "f1: me", "stop f1", "start", "f2: you"])
        #expect(steps(of: model) == ["user", "code"])
        #expect(model.step?.flowId == "f2")
    }

    @Test func theAnswersToTheStepsBeforeAreGivenAgain() async {
        let server = Server([Self.menu, Self.form("user"), Self.form("code"), Self.done])
        let model = await model(server)
        await model.choose("b")
        await submit("me", in: model)
        model.goBack(to: 2)
        await submit("you", in: model)
        #expect(server.log.suffix(4) == ["stop f1", "start", "f2: b", "f2: you"])
        #expect(steps(of: model) == ["pick", "user", "code"])
    }

    @Test func aFlowThatGoesAnotherWayIsShownWhereItIs() async {
        let server = Server([Self.menu, Self.form("user"), Self.form("code")])
        let model = await model(server)
        await model.choose("b")
        await submit("me", in: model)
        model.goBack(to: 2)
        server.steps[1] = Self.form("other")
        await submit("you", in: model)
        // In place of the page that is no step of the flow any more, which is not gone back to.
        #expect(steps(of: model) == ["pick", "other"])
        #expect(model.canGoBack(from: 1))
        // The answer was for another step: it is not sent.
        #expect(!server.log.contains("f2: you"))
        #expect(!model.isSending)
    }

    @Test func aFlowThatDoesNotStartAgainSaysWhyAndCanBeTriedAgain() async {
        let server = Server([Self.form("user"), Self.form("code")])
        let model = await model(server)
        await submit("me", in: model)
        model.goBack(to: 1)
        let answered = server.steps
        server.steps = []
        await submit("you", in: model)
        #expect(model.sendError == "No such step")
        #expect(!model.isSending)

        server.steps = answered
        await submit("you", in: model)
        #expect(steps(of: model) == ["user", "code"])
        #expect(model.page(at: 0).sendError == nil)
    }

    /// A discovered device's flow is gone once it is answered, and one that follows another cannot be
    /// started on its own.
    @Test func aFlowThatCannotBeStartedAgainDoesNotGoBack() async {
        let server = Server([Self.form("user"), Self.form("code")])
        let found = await model(server, start: .resume(type: .configFlow, flowId: "f1", handler: "demo"))
        // Reading a flow that is there answers nothing.
        #expect(server.log == ["read f1"])
        await submit("me", in: found)
        #expect(steps(of: found) == ["user", "code"])
        #expect(!found.canGoBack(from: 1))

        let handing = Server([
            Self.form("user"),
            Self.done.merging(["next_flow": ["config_subentries_flow", "s1"]]),
        ])
        let model = await model(handing)
        // The flow that follows is read once the first one is done.
        handing.onFetch = { handing.steps[1] = Self.form("sub") }
        await submit("me", in: model)
        #expect(steps(of: model) == ["user", "sub"])
        #expect(!model.canGoBack(from: 1))
    }

    /// The answer was on its way: what it made is there, and is said.
    @Test func whatAFlowMadeWhileTheUserWentBackIsSaid() async {
        let server = Server([Self.form("user"), Self.form("code"), Self.done])
        let model = await model(server)
        await submit("me", in: model)
        server.onSubmit = { model.goBack(to: 1) }
        await submit("1234", in: model)
        #expect(steps(of: model) == ["user", "create_entry"])
        #expect(model.isDone)
        await model.leave()
        #expect(!server.log.contains("stop f1"))
    }

    @Test func anAnswerToAPageTheUserWentBackFromIsLetGo() async {
        let server = Server([Self.form("user"), Self.form("code"), Self.form("third")])
        let model = await model(server)
        await submit("me", in: model)
        server.onSubmit = { model.goBack(to: 1) }
        await submit("1234", in: model)
        #expect(steps(of: model) == ["user"])
        #expect(!model.isSending)
    }

    /// The user went back and answered again before the first answer came.
    @Test func whatTheFirstFlowMadeTakesThePlaceOfTheSecond() async {
        let server = Server([Self.form("user"), Self.form("code"), Self.done])
        let model = await model(server)
        await submit("me", in: model)
        server.onSubmit = {
            server.onSubmit = {}
            model.goBack(to: 1)
            server.steps[1] = Self.form("again")
            await submit("you", in: model)
            #expect(steps(of: model) == ["user", "again"])
            server.steps = [Self.done.merging(["flow_id": "f1"])]
            server.restart()
        }
        await submit("1234", in: model)
        #expect(steps(of: model) == ["user", "again", "create_entry"])
        #expect(model.isDone)
        #expect(!model.isSending)
        // The second flow would go on without anybody to answer it.
        #expect(server.log.filter { $0 == "stop f2" }.count == 1)
        await model.leave()
        #expect(server.log.last == "stop f2")
    }

    /// A flow that stopped is no news to a user who left it.
    @Test func aFlowThatStopsOnceTheUserWentBackIsLetGo() async {
        let stopped: HADashboardValue = ["type": "abort", "handler": "demo", "reason": "timeout"]
        let server = Server([Self.form("user"), Self.form("code"), stopped])
        let model = await model(server)
        await submit("me", in: model)
        server.onSubmit = { model.goBack(to: 1) }
        await submit("1234", in: model)
        #expect(steps(of: model) == ["user"])
    }

    /// The user goes back once more while the flow is taken to the page that is shown.
    @Test func aFlowStartedForAPageTheUserLeftIsStopped() async {
        let server = Server([Self.menu, Self.form("user"), Self.form("code"), Self.done])
        let model = await model(server)
        await model.choose("b")
        await submit("me", in: model)
        model.goBack(to: 2)
        server.onCreate = { model.goBack(to: 1) }
        await submit("you", in: model)
        #expect(steps(of: model) == ["pick"])
        #expect(!model.isSending)
        #expect(server.log.suffix(3) == ["stop f1", "start", "stop f2"])
    }

    /// Nor is one started at all when that happens while the old one is being stopped.
    @Test func noFlowIsStartedForAPageTheUserLeft() async {
        let server = Server([Self.menu, Self.form("user"), Self.form("code"), Self.done])
        let model = await model(server)
        await model.choose("b")
        await submit("me", in: model)
        model.goBack(to: 2)
        server.onDelete = { model.goBack(to: 1) }
        await submit("you", in: model)
        #expect(steps(of: model) == ["pick"])
        #expect(server.log.last == "stop f1")
    }

    /// The events are followed by the flow, and not by a page, which another one covers.
    @Test func theServersWordMovesTheFlowOn() async {
        let server = Server([Self.working])
        let model = await model(server)
        let (events, sender) = AsyncStream<HADashboardValue>.makeStream()
        model.follow(events)
        server.steps[0] = Self.done
        sender.yield(["data": ["flow_id": "another"]])
        sender.yield(["data": ["flow_id": "f1"]])
        for _ in 0 ..< 200 where !model.isDone {
            try? await Task.sleep(for: .milliseconds(10))
        }
        #expect(model.isDone)
        #expect(server.log == ["start", "read f1"])
    }
}
