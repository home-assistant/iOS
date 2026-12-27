import Foundation
import HADashboardKit
import HADashboardPanelsKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// What the bar's "Add to Home Assistant" opens, where an integration's setup leads, and what is
/// said of what was added.
///
/// `.isolatedEnvironment`: each test installs a stub server of its own in its own `Current`. The one
/// that reads the toast is `.sharedState` too: the toasts' presenter is the whole process's.
@Suite(.isolatedEnvironment)
@MainActor
struct NativeHomeViewModelAdditionsTests {
    /// What a user goes on with while the server is asked what a setup made.
    enum Meanwhile: CaseIterable {
        case anotherPage, aPushedScreen, anEditor, addingAgain
    }

    /// The home of a server whose device registry has the devices of `entries`, one for each.
    private func viewModel(
        isAdmin: Bool = true,
        entries: [String] = []
    ) async -> NativeHomeViewModel {
        await viewModelAndStub(isAdmin: isAdmin, entries: entries).viewModel
    }

    private func viewModelAndStub(
        isAdmin: Bool = true,
        entries: [String] = []
    ) async -> (viewModel: NativeHomeViewModel, stub: NativeHomeStubServer) {
        let home = NativeHomeStubServer.homeReply(isAdmin: isAdmin)
        let devices = entries.enumerated().map { index, entry in
            ["id": "device-\(index)", "name": "Device \(index)", "config_entries": [entry]] as [String: Any]
        }
        let stub = NativeHomeStubServer.install(reply: { request in
            request.type.command == "config/device_registry/list" ? HAData(value: devices) : home(request)
        })
        let viewModel = await stub.loadedViewModel()
        // What is gone to is pushed over the home; over a page with no stack it would be a sheet.
        viewModel.router.didMove(to: "/home")
        return (viewModel, stub)
    }

    private func step(_ type: String, result: HADashboardValue = .null) throws -> DataEntryFlowStep {
        try #require(DataEntryFlowStep([
            "type": .string(type), "flow_id": "flow", "handler": "hue", "result": result,
        ]))
    }

    @Test(arguments: [true, false])
    func onlyAnAdministratorAdds(isAdmin: Bool) async {
        let viewModel = await viewModel(isAdmin: isAdmin)
        #expect(viewModel.canAdd == isAdmin)
        viewModel.stop()
    }

    @Test(arguments: [NativeHomeAddition.deviceOrIntegration, .area, .person])
    func whatIsAddedInASheetIsPresented(addition: NativeHomeAddition) async {
        let viewModel = await viewModel()
        viewModel.add(addition)
        #expect(viewModel.router.addition == addition)
        #expect(viewModel.router.path.isEmpty)
        viewModel.stop()
    }

    @Test func anAutomationIsCreatedOnItsEditorsPage() async throws {
        let viewModel = await viewModel()
        let page = try #require(NativeSettingsPage(address: "/config/automation/edit/new"))
        viewModel.add(.automation)
        #expect(viewModel.router.addition == nil)
        #expect(viewModel.router.editor?.route == page.route)
        #expect(viewModel.router.path.isEmpty)
        viewModel.stop()
    }

    @Test(arguments: [
        // The entries of the server's devices, and where the setup of "mine" leads.
        (["mine", "other"], "/config/devices/device/device-0"),
        (["mine", "mine"], "/config/integrations/integration/hue"),
        (["other"], "/config/integrations/integration/hue"),
    ])
    func aSetupLeadsToWhatItMade(entries: [String], address: String) async throws {
        let viewModel = await viewModel(entries: entries)
        viewModel.add(.deviceOrIntegration)

        try await viewModel.finishAddingIntegration(step(
            "create_entry",
            result: ["entry_id": "mine", "domain": "hue"]
        ))

        #expect(viewModel.router.addition == nil)
        let page = try #require(NativeSettingsPage(address: address))
        #expect(viewModel.router.path == [page.route])
        viewModel.stop()
    }

    @Test(arguments: Meanwhile.allCases)
    func aUserWhoWentOnIsLeftWhereTheyAre(meanwhile: Meanwhile) async throws {
        let (viewModel, stub) = await viewModelAndStub(entries: ["mine"])
        let router = viewModel.router
        viewModel.add(.deviceOrIntegration)
        let command = "config/device_registry/list"
        let before = stub.sent(command).count
        stub.connection.hold(command)
        let made = try step("create_entry", result: ["entry_id": "mine", "domain": "hue"])
        let finishing = Task { await viewModel.finishAddingIntegration(made) }
        for _ in 0 ..< 500 where stub.sent(command).count == before {
            try await Task.sleep(for: .milliseconds(10))
        }
        try #require(stub.sent(command).count == before + 1)
        #expect(router.addition == nil)

        switch meanwhile {
        case .anotherPage: router.didMove(to: "/energy")
        case .aPushedScreen: router.openPage("/config/person")
        case .anEditor: router.isEditingHome = true
        case .addingAgain: viewModel.add(.deviceOrIntegration)
        }
        let place = router.place
        stub.connection.release()
        await finishing.value

        #expect(router.place == place)
        viewModel.stop()
    }

    @Test func aSetupThatNamesNoEntryLeadsToItsIntegration() async throws {
        let viewModel = await viewModel(entries: ["mine"])

        try viewModel.integrationSetupEnded(step("create_entry"))
        for _ in 0 ..< 500 where viewModel.router.path.isEmpty {
            try await Task.sleep(for: .milliseconds(20))
        }

        let page = try #require(NativeSettingsPage(address: "/config/integrations/integration/hue"))
        #expect(viewModel.router.path == [page.route])
        viewModel.stop()
    }

    @Test func aSetupThatMadeNothingLeavesTheListUp() async throws {
        let viewModel = await viewModel()
        viewModel.add(.deviceOrIntegration)

        await viewModel.finishAddingIntegration(nil)
        try await viewModel.finishAddingIntegration(step("abort"))

        #expect(viewModel.router.addition == .deviceOrIntegration)
        #expect(viewModel.router.path.isEmpty)
        viewModel.stop()
    }

    @available(iOS 18, *)
    @Test(.sharedState, arguments: [true, false])
    func whatWasAddedIsSaidWithAWayToIt(isArea: Bool) async throws {
        let viewModel = await viewModel()
        if isArea {
            viewModel.sayAreaIsCreated("attic")
        } else {
            viewModel.sayPersonIsAdded()
        }

        let toast = try #require(ToastPresenter.shared.toast)
        let words = L10n.NativeHome.Menu.Add.self
        #expect(
            toast
                .title ==
                (
                    isArea ? FrontendStrings.uiPanelLovelaceMenuCreateAreaSuccess : FrontendStrings
                        .uiPanelLovelaceMenuAddPersonSuccess
                )
        )
        #expect(
            toast
                .actionTitle ==
                (
                    isArea ? FrontendStrings.uiPanelLovelaceMenuCreateAreaAction : FrontendStrings
                        .uiPanelLovelaceMenuAddPersonAction
                )
        )

        toast.action?()
        #expect(ToastPresenter.shared.toast == nil)
        let page = try #require(NativeSettingsPage(address: isArea ? "/config/areas/area/attic" : "/config/person"))
        #expect(viewModel.router.path == [page.route])
        viewModel.stop()
    }
}
