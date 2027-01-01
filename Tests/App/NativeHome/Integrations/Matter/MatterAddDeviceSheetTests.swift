#if os(iOS)
import Foundation
import HADashboardPanelsKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing

/// The add Matter device sheet, step by step.
@Suite(.sharedState)
@MainActor
struct MatterAddDeviceSheetTests {
    private func show(
        _ host: MatterAddDeviceHost,
        model: MatterAddDeviceModel? = nil,
        opens: @escaping (String) -> Void = { _ in }
    ) async -> SwiftUIScreenDriver {
        host.destination = DashboardConfigDestination { address in
            AnyView(Text("Page").navigationTitle("Page").onAppear { opens(address) })
        }
        let driver = SwiftUIScreenDriver(
            MatterAddDeviceSheet(host: host, model: model ?? MatterAddDeviceModel(host: host))
                .modifier(host.surroundings())
                .environmentObject(host.context)
        )
        // SwiftUI does not keep a window without a scene up to date.
        driver.window.windowScene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        driver.window.layer.speed = 100
        await driver.waitUntil { host.listenerCount("device_registry_updated") == 1 }
        await driver.settle()
        return driver
    }

    private func says(_ text: String, in driver: SwiftUIScreenDriver) async -> Bool {
        let deadline = Date().addingTimeInterval(30)
        while Date() < deadline {
            if await driver.accessibilityLabels().contains(where: { $0.contains(text) }) {
                return true
            }
        }
        return false
    }

    private func tap(_ text: String, in driver: SwiftUIScreenDriver) async -> Bool {
        guard await says(text, in: driver),
              let label = await driver.accessibilityLabels().first(where: { $0.hasPrefix(text) }) else {
            return false
        }
        return await driver.tapButton(titled: label)
    }

    @Test func aNewDeviceIsAddedNamedAndItsPageOpens() async {
        let host = MatterAddDeviceHost()
        host.setUp = {
            host.devices.append(MatterAddDeviceHost.device("new", node: "deviceid_2", name: "Sensor"))
            return .success("Hall sensor")
        }
        var opened: [String] = []
        let driver = await show(host, opens: { opened.append($0) })
        defer { driver.close() }

        await #expect(tap("No. It’s new.", in: driver))
        await #expect(driver.waitUntil { driver.topTitle == "Device added" })
        // What was added is not gone back from.
        await #expect(driver.waitUntil {
            driver.navigationController?.topViewController?.navigationItem.hidesBackButton == true
        })
        await #expect(says("Device name", in: driver))
        await #expect(tap("Finish", in: driver))

        await #expect(driver.waitUntil { !opened.isEmpty })
        #expect(opened.first == "/config/devices/device/new")
        #expect(host.registryRequests.contains(
            .updateDevice(deviceId: "new", changes: ["name_by_user": "Hall sensor"])
        ))
    }

    @Test func aDeviceThatCannotAddOneSaysWhatCan() async {
        let host = MatterAddDeviceHost()
        host.canAddMatterDevices = false
        let driver = await show(host)
        defer { driver.close() }
        await #expect(tap("No. It’s new.", in: driver))
        await #expect(says("You need to use the Home Assistant Companion app", in: driver))
        #expect(driver.depth == 2)
        await driver.pop()
        await #expect(says("Is your device already added to another Matter controller?", in: driver))
        #expect(host.handedOver.isEmpty)
    }

    @Test func aRefusedThreadNetworkIsAskedAbout() async {
        let host = MatterAddDeviceHost()
        host.threadRefusal = "No keychain"
        let driver = await show(host)
        defer { driver.close() }
        await #expect(tap("No. It’s new.", in: driver))
        await #expect(driver.waitUntil { driver.alert?.title?.contains("No keychain") == true })
        #expect(driver.alert?.actions.count == 2)
        await driver.tapAlertButton(L10n.cancelLabel)
        await #expect(says("Is your device already added to another Matter controller?", in: driver))
        #expect(host.setUpCount == 0)

        await #expect(tap("No. It’s new.", in: driver))
        await #expect(driver.waitUntil { driver.alert?.title?.contains("No keychain") == true })
        await driver.tapAlertButton(L10n.continueLabel)
        await #expect(driver.waitUntil { host.setUpCount == 1 })
    }

    /// A step is a page over the one before it, with the system's own way back.
    @Test func eachStepIsPushedOverTheOneBefore() async throws {
        let driver = await show(MatterAddDeviceHost())
        defer { driver.close() }
        await #expect(tap("Yes. It’s already in use.", in: driver))
        await #expect(says("Which controller is it connected to?", in: driver))
        #expect(driver.depth == 2)
        let item = try #require(driver.navigationController?.topViewController?.navigationItem)
        #expect(!item.hidesBackButton)
        #expect((item.leftBarButtonItems ?? []).isEmpty)
    }

    /// Pushed on a list, the flow is left for the list from any of its steps.
    @Test func whatCannotBeGoneBackFromLeavesForTheList() async {
        let host = MatterAddDeviceHost()
        host.canAddMatterDevices = false
        let driver = SwiftUIScreenDriver(
            PushedFlow(host: host).environmentObject(host.context)
        )
        driver.window.windowScene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        driver.window.layer.speed = 100
        defer { driver.close() }
        await #expect(tap("No. It’s new.", in: driver))
        await #expect(driver.waitUntil { driver.depth == 3 })
        await #expect(tap("OK", in: driver))
        await #expect(driver.waitUntil { driver.topTitle == "List" && driver.depth == 1 })
    }

    private struct PushedFlow: View {
        let host: MatterAddDeviceHost
        @State private var isShown = true

        var body: some View {
            Text(verbatim: "The list")
                .navigationTitle("List")
                .navigationDestination(isPresented: $isShown) {
                    MatterAddDeviceSheet(host: host, isPushed: true)
                }
        }
    }

    /// Every controller says how to share the device from there, and leads back to the choice.
    @Test(arguments: [
        ["Google Home", "I can't find Home Assistant on the list", "Paste the code you just received"],
        ["Apple Home", "Paste the code you just received"],
        ["Other controllers", "Search for the sharing mode"],
    ])
    func aDeviceOfAnotherControllerIsSharedFromThere(path: [String]) async {
        let driver = await show(MatterAddDeviceHost())
        defer { driver.close() }
        await #expect(tap("Yes. It’s already in use.", in: driver))
        for button in path.dropLast() {
            await #expect(tap(button, in: driver))
        }
        await #expect(says(path[path.count - 1], in: driver))
        for _ in path.dropLast() {
            await driver.pop()
        }
        await #expect(says("Which controller is it connected to?", in: driver))
    }

    @Test func aCodeAddsTheDevice() async {
        let host = MatterAddDeviceHost()
        let driver = await show(host)
        defer { driver.close() }
        await #expect(tap("Yes. It’s already in use.", in: driver))
        await #expect(tap("Other controllers", in: driver))
        await #expect(driver.waitUntil { !driver.views(of: UITextField.self).isEmpty })
        await driver.type("3497-011-2332")
        await #expect(tap("Add device", in: driver))
        await #expect(driver.waitUntil {
            host.integrationRequests == [.matter(.commission(code: "3497-011-2332", networkOnly: true))]
        })
    }

    @Test(arguments: ["device", "entity"])
    func whatCouldNotBeSavedIsSaid(refused: String) async {
        let host = MatterAddDeviceHost()
        host.setUp = {
            host.devices.append(MatterAddDeviceHost.device("new", node: "deviceid_2", name: "Sensor"))
            host.entities.append(MatterAddDeviceHost.entity("binary_sensor.door", device: "new"))
            return .success("Hall sensor")
        }
        host.entries = ["binary_sensor.door": ["entity_id": "binary_sensor.door", "original_device_class": "door"]]
        host.refusals = [refused: DashboardPanelError(message: "Not allowed")]
        let model = MatterAddDeviceModel(host: host)
        let driver = await show(host, model: model)
        defer { driver.close() }
        await #expect(tap("No. It’s new.", in: driver))
        await #expect(driver.waitUntil { model.mainEntity != nil })
        model.deviceClass = "window"
        await #expect(tap("Finish", in: driver))
        await #expect(driver.waitUntil { model.error != nil || driver.alert != nil })
        #expect((model.error ?? driver.alert?.message)?.contains("Error updating \(refused): Not allowed") == true)
    }

    /// The previews' host cannot add a Matter device: nothing of a system set-up is behind it.
    @Test func thePreviewsHostAddsNone() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        #expect(!host.canAddMatterDevices)
        await #expect(host.handOverThreadNetwork(nil) == nil)
        await #expect(host.addMatterDevice() == .failure(DashboardPanelError(message: nil)))
    }
}
#endif
