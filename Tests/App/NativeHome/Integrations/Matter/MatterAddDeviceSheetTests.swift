#if os(iOS)
import Foundation
import HADashboardPanelsKit
@testable import HomeAssistant
import SharedTesting
import SwiftUI
import Testing

/// The add Matter device sheet, step by step.
@Suite(.sharedState)
@MainActor
struct MatterAddDeviceSheetTests {
    private func show(_ host: MatterAddDeviceHost, opens: @escaping (String) -> Void = { _ in }) async
        -> SwiftUIScreenDriver {
        let driver = SwiftUIScreenDriver(
            MatterAddDeviceSheet(host: host)
                .environmentObject(host.context)
                .environment(\.dashboardConfigDestination, DashboardConfigDestination { address in
                    AnyView(Text("Page").navigationTitle("Page").onAppear { opens(address) })
                })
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
        let driver = await show(host) { opened.append($0) }
        defer { driver.close() }

        await #expect(tap("No. It’s new.", in: driver))
        await #expect(driver.waitUntil { driver.topTitle == "Device added" })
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
        await #expect(driver.tapBarButton(titled: "Back"))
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
    }
}
#endif
