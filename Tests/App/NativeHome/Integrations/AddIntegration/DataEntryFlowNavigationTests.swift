// swiftformat:disable hoistAwait
#if os(iOS)
import Foundation
@testable import HADashboardPanelsKit
@testable import HomeAssistant
import SharedTesting
import SwiftUI
import Testing

/// The steps of a config flow on a real navigation stack: each is pushed over the one before, the back
/// button leads to it, and the flow closes as a whole from any of them.
@Suite(.serialized, .sharedState)
@MainActor
struct DataEntryFlowNavigationTests {
    /// A flow of a menu, a form and its end.
    private final class Server {
        private(set) var submitted: [HADashboardValue] = []
        private var answers = 0

        func send(_ request: DataEntryFlowServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
            switch request {
            case .create:
                answers = 0
            case let .submit(_, _, data):
                submitted.append(data)
                answers += 1
            case .delete:
                return .success(.null)
            default:
                return .success(["resources": [
                    "component.demo.config.step.pick.title": "Pick one",
                    "component.demo.config.step.pick.menu_options.a": "First way",
                    "component.demo.config.step.user.title": "Sign in",
                ]])
            }
            let steps: [HADashboardValue] = [
                ["type": "menu", "flow_id": "f", "handler": "demo", "step_id": "pick", "menu_options": ["a"]],
                [
                    "type": "form", "flow_id": "f", "handler": "demo", "step_id": "user",
                    "data_schema": [["name": "host", "type": "string", "default": "10.0.0.2"]],
                ],
                ["type": "create_entry", "flow_id": "f", "handler": "demo", "title": "Demo"],
            ]
            return .success(steps[min(answers, steps.count - 1)])
        }
    }

    private struct FlowPage: View {
        let host: DashboardPanelsPreviewHost
        let server: Server
        /// Whether the flow is pushed on the stack of a list.
        let isPushed: Bool
        @State private var isShown = true

        var body: some View {
            if isPushed {
                Button(String("Open")) { isShown = true }
                    .navigationTitle("List")
                    .navigationDestination(isPresented: $isShown) { flow }
            } else {
                flow
            }
        }

        private var flow: some View {
            DashboardDataEntryFlowPage(
                host: host,
                model: DashboardDataEntryFlowModel(start: .config(handler: "demo"), send: server.send),
                isPushed: isPushed
            )
        }
    }

    private struct FlowSheet: View {
        let host: DashboardPanelsPreviewHost
        let model: DashboardDataEntryFlowModel
        @State private var isShown = true

        var body: some View {
            Text(verbatim: "Under it").sheet(isPresented: $isShown) {
                NavigationStack { DashboardDataEntryFlowPage(host: host, model: model) }
                    .environmentObject(host.context)
            }
        }
    }

    private func open(_ server: Server, isPushed: Bool = false) async -> SwiftUIScreenDriver {
        let host = DashboardIntegrationsPreviewFixtures.host()
        let driver = SwiftUIScreenDriver(
            NavigationStack { FlowPage(host: host, server: server, isPushed: isPushed) }
                .environmentObject(host.context)
        )
        driver.window.windowScene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        driver.window.layer.speed = 100
        await driver.settle()
        return driver
    }

    private func says(_ label: String, in driver: SwiftUIScreenDriver) async -> Bool {
        let deadline = Date().addingTimeInterval(20)
        while Date() < deadline {
            if await driver.accessibilityLabels().contains(label) {
                return true
            }
        }
        return false
    }

    private func tap(_ label: String, in driver: SwiftUIScreenDriver) async -> Bool {
        let deadline = Date().addingTimeInterval(20)
        while Date() < deadline {
            if await driver.accessibilityLabels().contains(label) {
                return await driver.tapButton(titled: label)
            }
        }
        return false
    }

    @Test func aStepIsPushedAndTheBackButtonLeadsToTheOneBefore() async {
        let server = Server()
        let driver = await open(server)
        defer { driver.close() }
        #expect(await driver.waitUntil { driver.topTitle == "Pick one" })
        #expect(driver.depth == 1)

        #expect(await tap("First way", in: driver))
        #expect(await driver.waitUntil { driver.topTitle == "Sign in" && driver.depth == 2 })
        #expect(driver.navigationController?.topViewController?.navigationItem.hidesBackButton == false)

        await driver.pop()
        #expect(await driver.waitUntil { driver.topTitle == "Pick one" && driver.depth == 1 })
        // And forward again, by the same way.
        #expect(await tap("First way", in: driver))
        #expect(await driver.waitUntil { driver.topTitle == "Sign in" && driver.depth == 2 })
        #expect(server.submitted == [["next_step_id": "a"], ["next_step_id": "a"]])
    }

    /// From the last of its pages a flow that was pushed on a list leads back to the list, whatever is
    /// between.
    @Test func aFlowThatIsDoneLeavesAllItsPages() async {
        let driver = await open(Server(), isPushed: true)
        defer { driver.close() }
        #expect(await tap("First way", in: driver))
        #expect(await driver.waitUntil { driver.topTitle == "Sign in" && driver.depth == 3 })
        #expect(await tap("Submit", in: driver))
        #expect(await driver.waitUntil { driver.depth == 4 })
        // What is made is not gone back from.
        #expect(await driver.waitUntil {
            driver.navigationController?.topViewController?.navigationItem.hidesBackButton == true
        })
        #expect(await tap("Finish", in: driver))
        #expect(await driver.waitUntil { driver.topTitle == "List" && driver.depth == 1 })
        // The list knows that it went, and opens it again.
        #expect(await tap("Open", in: driver))
        #expect(await driver.waitUntil { driver.depth == 2 })
    }

    /// A sheet goes as a whole too, with what the flow made told once.
    @Test func aFlowInASheetClosesItFromItsLastPage() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        let model = DashboardDataEntryFlowModel(start: .config(handler: "demo"), send: Server().send)
        let driver = SwiftUIScreenDriver(FlowSheet(host: host, model: model))
        defer { driver.close() }
        driver.window.windowScene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        driver.window.layer.speed = 100
        #expect(await driver.waitUntil { model.step?.stepId == "pick" && driver.presented != nil })
        await model.choose("a")
        await model.submit()
        #expect(model.pages.count == 3)
        #expect(await tap("Finish", in: driver))
        #expect(await driver.waitUntil { driver.presented == nil })
    }

    // MARK: The devices a flow added

    /// The last page of a flow that added a lamp.
    ///
    /// - Parameter name: What the user calls the lamp, `nil` to leave it as it is.
    private func endPage(
        naming name: HADashboardValue? = "Reading lamp",
        saving answer: Result<HADashboardValue, DashboardPanelError> = .success(.null),
        inSheet: Bool = false,
        close: @escaping () -> Void = {}
    ) async throws -> SwiftUIScreenDriver {
        let devices = DataEntryFlowDevicesModel(
            entryId: "demo",
            config: { request in
                .success(request == .devices ? [["id": "lamp", "name": "Lamp", "config_entries": ["demo"]]] : [])
            },
            registries: { _ in answer },
            changes: { AsyncStream { $0.finish() } }
        )
        await devices.follow()
        if let name {
            try devices.setData(["name_by_user": name], of: #require(devices.devices.first))
        }
        let start = DataEntryFlowStart.config(handler: "demo")
        let step = try #require(DataEntryFlowStep([
            "type": "create_entry", "flow_id": "f", "handler": "demo", "title": "Demo",
        ]))
        let host = DashboardIntegrationsPreviewFixtures.host()
        let page = DataEntryFlowEndPage(
            devices: devices,
            step: step,
            type: start.type,
            words: DataEntryFlowWords(start: start, translations: [:]),
            close: close
        )
        .environmentObject(host.context)
        let driver = SwiftUIScreenDriver(
            inSheet ? AnyView(Color.clear.sheet(isPresented: .constant(true)) { pushed(page) }) : AnyView(page)
        )
        driver.window.windowScene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        driver.window.layer.speed = 100
        await driver.settle()
        return driver
    }

    /// A page over the first one of a sheet, as the last step of a flow is.
    private func pushed(_ page: some View) -> some View {
        NavigationStack {
            Text(verbatim: "First step")
                .navigationDestination(isPresented: .constant(true)) { page }
        }
    }

    /// What was filled in would be lost with the sheet.
    @Test(arguments: [true, false])
    func aSheetWithSomethingToSaveIsNotSwipedAway(isNamed: Bool) async throws {
        let driver = try await endPage(naming: isNamed ? "Reading lamp" : nil, inSheet: true)
        defer { driver.close() }
        #expect(await says("Finish", in: driver))
        #expect(await driver.waitUntil { driver.presented?.isModalInPresentation == isNamed })
    }

    @Test func theFlowIsLeftOnceItsDevicesAreSaved() async throws {
        var closed = 0
        let driver = try await endPage(saving: .success(.null)) { closed += 1 }
        defer { driver.close() }
        #expect(await tap("Finish", in: driver))
        #expect(await driver.waitUntil { closed == 1 })
    }

    @Test func whatCouldNotBeSavedIsSaidBeforeTheFlowIsLeft() async throws {
        var closed = 0
        let refusal = DashboardPanelError(message: "No room")
        let driver = try await endPage(saving: .failure(refusal)) { closed += 1 }
        defer { driver.close() }
        #expect(await tap("Finish", in: driver))
        #expect(await driver.waitUntil {
            (driver.presented as? UIAlertController)?.title == "Error updating device: No room"
        })
        #expect(closed == 0)
    }
}
#endif
