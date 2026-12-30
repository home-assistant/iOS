@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// The device naming step: saving hands the name to the auth flow, a rejected name is explained
/// inline, and Cancel ends the flow.
@Suite(.sharedState)
@MainActor
struct DeviceNameViewTests {
    private final class Calls {
        var saved: [String] = []
        var cancelled = 0
    }

    private func show(_ request: OnboardingDeviceNameRequest) async -> SwiftUIScreenDriver {
        await SwiftUIScreenDriver.show(DeviceNameView(request: request), size: CGSize(width: 390, height: 844))
    }

    @Test func suggestsTheDeviceNameBeforeEditing() async throws {
        let previous = Current.device.deviceName
        Current.device.deviceName = { "Office Mac" }
        defer { Current.device.deviceName = previous }

        let request = OnboardingDeviceNameRequest(onSave: { _, _ in }, onCancel: {})
        let view = DeviceNameView(request: request, useSimulatorName: false)
        let driver = await SwiftUIScreenDriver.show(view, size: CGSize(width: 390, height: 844))
        defer { driver.close() }

        let field = try #require(driver.views(of: UITextField.self).first)
        #expect(field.text == "Office Mac")
    }

    @Test func suggestsASimulatorNameInDebugBuilds() async throws {
        let request = OnboardingDeviceNameRequest(onSave: { _, _ in }, onCancel: {})
        let driver = await show(request)
        defer { driver.close() }

        let name = try #require(driver.views(of: UITextField.self).first?.text)
        #expect(name.hasPrefix("Simulator "))
        #expect(name.count == "Simulator ".count + 4)
    }

    @Test func savesTheNameAndExplainsARejection() async throws {
        let calls = Calls()
        let request = OnboardingDeviceNameRequest(
            onSave: { name, _ in calls.saved.append(name) },
            onCancel: { calls.cancelled += 1 }
        )
        let driver = await show(request)
        defer { driver.close() }

        await driver.type("Kitchen iPad")
        await #expect(driver.tapButton(titled: L10n.DeviceName.PrimaryButton.title))
        #expect(calls.saved == ["Kitchen iPad"])
        #expect(request.isSaving)
        // The progress indicator replaces nothing; the field stays put while saving.
        await driver.settle()

        request.fail(with: "That name is already taken")
        await driver.settle()
        let labels = await driver.accessibilityLabels()
        #expect(labels.contains("That name is already taken"))
        #expect(!request.isSaving)
    }

    @Test func returnSavesAValidName() async throws {
        let calls = Calls()
        let request = OnboardingDeviceNameRequest(onSave: { name, _ in calls.saved.append(name) }, onCancel: {})
        let driver = await show(request)
        defer { driver.close() }

        await driver.type("TV")
        await driver.pressReturn()
        #expect(calls.saved.isEmpty)

        await driver.type("Living room TV")
        await driver.pressReturn()
        #expect(calls.saved == ["Living room TV"])
    }

    @Test func cancelEndsTheFlow() async throws {
        let calls = Calls()
        let request = OnboardingDeviceNameRequest(onSave: { _, _ in }, onCancel: { calls.cancelled += 1 })
        let driver = await show(request)
        defer { driver.close() }

        await #expect(driver.tapBarButton(titled: L10n.cancelLabel))
        #expect(calls.cancelled == 1)
    }
}
