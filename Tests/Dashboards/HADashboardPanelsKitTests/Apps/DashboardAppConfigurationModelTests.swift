#if os(iOS)
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

/// What an app's configuration page asks of the server, and in which order, on the stand-in for a
/// server with the Supervisor.
@MainActor
struct DashboardAppConfigurationModelTests {
    private let strings = DashboardAppsStrings()
    private typealias Model = DashboardAppConfigurationModel<DashboardPanelsPreviewHost>

    private func model(_ slug: String, host: DashboardPanelsPreviewHost) async -> Model {
        let model = Model(host: host, slug: slug)
        await model.load(strings: strings)
        return model
    }

    @Test func theConfigurationIsReadWithTheAudioDevices() async {
        let host = DashboardAppsPreviewFixtures.host()
        let model = await model("core_mosquitto", host: host)
        #expect(host.appsServer.requests == [.app(slug: "core_mosquitto"), .audioHardware])
        #expect(model.canShowForm)
        #expect(!model.isEditingText)
        #expect(model.options["certfile"] == "fullchain.pem")
        #expect(model.ports == ["1883/tcp": 1883, "1884/tcp": 1884, "8883/tcp": 8883, "8884/tcp": nil])
        #expect(model.inputDevices.map(\.id) == ["default", "alsa_input.usb-mic"])
        #expect(model.outputDevices.map(\.name) == ["Default", "HDMI", "USB speaker"])
        #expect(model.input == "default")
        // Nothing has changed yet: nothing to save.
        #expect(!model.canSaveOptions)
        #expect(!model.canSaveNetwork)
    }

    @Test func optionsOfAKindTheFormDoesNotShowAreEditedAsText() async {
        let host = DashboardAppsPreviewFixtures.host()
        let model = await model("local_legacy", host: host)
        #expect(!model.canShowForm)
        #expect(model.isEditingText)
        #expect(model.editedOptions == ["devices": ["/dev/ttyUSB0"], "mode": "bridge"])
        model.optionsText = "mode: [bridge"
        #expect(model.editedOptions == nil)
        #expect(!model.canSaveOptions)
        // An app without audio is not asked for the devices.
        #expect(host.appsServer.requests == [.app(slug: "local_legacy")])
    }

    @Test func optionsAreValidatedThenSavedAndARestartSuggestedToARunningApp() async {
        let host = DashboardAppsPreviewFixtures.host()
        let model = await model("core_mosquitto", host: host)
        model.options["require_certificate"] = true
        #expect(model.canSaveOptions)
        await model.saveOptions(strings: strings)
        let saved = HADashboardValue.object(model.options)
        #expect(saved["require_certificate"] == true)
        #expect(host.appsServer.requests.suffix(3) == [
            .validateOptions(slug: "core_mosquitto", options: saved),
            .setOptions(slug: "core_mosquitto", options: saved), .app(slug: "core_mosquitto"),
        ])
        #expect(model.isSuggestingRestart)
        #expect(!model.canSaveOptions)
        await model.restart(strings: strings)
        #expect(host.appsServer.requests.last == .restart(slug: "core_mosquitto"))
    }

    @Test func optionsTheSupervisorFindsInvalidAreNotSaved() async {
        let host = DashboardAppsPreviewFixtures.host()
        host.appsServer.optionsValidation = ["message": "Missing option 'logins'", "valid": false]
        let model = await model("core_mosquitto", host: host)
        model.options["require_certificate"] = true
        await model.saveOptions(strings: strings)
        #expect(model.optionsError == "Failed to save: Missing option 'logins'")
        #expect(!host.appsServer.requests.contains { request in
            if case .setOptions = request {
                return true
            }
            return false
        })
        #expect(!model.isSuggestingRestart)
    }

    @Test func theOptionsArePutBackToTheirDefaults() async {
        let host = DashboardAppsPreviewFixtures.host()
        let model = await model("core_mosquitto", host: host)
        await model.resetOptions(strings: strings)
        #expect(host.appsServer.requests.contains(.setOptions(slug: "core_mosquitto", options: nil)))
        host.appsServer.failure = (.setOptions(slug: "core_mosquitto", options: nil), "Busy")
        await model.resetOptions(strings: strings)
        #expect(model.optionsError == "Failed to reset: Busy")
    }

    @Test func theTextAndTheFormStartFromEachOther() async {
        let host = DashboardAppsPreviewFixtures.host()
        let model = await model("core_mosquitto", host: host)
        model.options["certfile"] = "other.pem"
        model.toggleText()
        #expect(model.isEditingText)
        #expect(model.optionsText.contains("other.pem"))
        model.optionsText = model.optionsText.replacingOccurrences(of: "other.pem", with: "third.pem")
        model.toggleText()
        #expect(!model.isEditingText)
        #expect(model.options["certfile"] == "third.pem")
    }

    @Test func thePortsAreSavedWithTheDisabledOnesAsNull() async {
        let host = DashboardAppsPreviewFixtures.host()
        let model = await model("core_mosquitto", host: host)
        model.ports["1883/tcp"] = .some(1900)
        #expect(model.canSaveNetwork)
        await model.saveNetwork(strings: strings)
        #expect(host.appsServer.requests.contains(.setNetwork(
            slug: "core_mosquitto",
            ports: ["1883/tcp": 1900, "1884/tcp": 1884, "8883/tcp": 8883, "8884/tcp": nil]
        )))
        #expect(model.isSuggestingRestart)
        await model.resetNetwork(strings: strings)
        #expect(host.appsServer.requests.contains(.setNetwork(slug: "core_mosquitto", ports: nil)))
        #expect(model.ports["1883/tcp"] == .some(1883))
        host.appsServer.failure = (.setNetwork(slug: "core_mosquitto", ports: nil), "Busy")
        await model.resetNetwork(strings: strings)
        #expect(model.networkError == "Failed to reset: Busy")
    }

    @Test func theAudioDevicesAreSavedWithTheDefaultAsNull() async {
        let host = DashboardAppsPreviewFixtures.host()
        let model = await model("core_mosquitto", host: host)
        model.output = "alsa_output.hdmi"
        await model.saveAudio(strings: strings)
        #expect(host.appsServer.requests.contains(
            .setAudio(slug: "core_mosquitto", input: nil, output: "alsa_output.hdmi")
        ))
        #expect(model.output == "alsa_output.hdmi")
        host.appsServer.failure = (.setAudio(slug: "core_mosquitto", input: nil, output: "alsa_output.hdmi"), "x")
        await model.saveAudio(strings: strings)
        #expect(model.audioError == "Failed to set audio device")
    }

    @Test func theAudioDevicesThatCannotBeReadLeaveTheDefault() async {
        let host = DashboardAppsPreviewFixtures.host()
        host.appsServer.failure = (.audioHardware, "No audio")
        let model = await model("core_mosquitto", host: host)
        #expect(model.audioError == "Failed to fetch audio hardware")
        #expect(model.inputDevices.map(\.id) == ["default"])
        #expect(model.outputDevices.map(\.id) == ["default"])
    }

    @Test func aSystemManagedAppIsLockedUntilControlIsTaken() async {
        let host = DashboardAppsPreviewFixtures.host()
        host.appsServer.apps["core_mosquitto"] = host.appsServer.apps["core_mosquitto"]?
            .merging(["system_managed": true])
        let model = await model("core_mosquitto", host: host)
        model.options["require_certificate"] = true
        model.ports["1883/tcp"] = .some(1900)
        #expect(model.isLocked)
        await model.saveOptions(strings: strings)
        await model.resetOptions(strings: strings)
        await model.saveNetwork(strings: strings)
        await model.resetNetwork(strings: strings)
        await model.saveAudio(strings: strings)
        #expect(host.appsServer.requests.allSatisfy { !$0.changesServer })
        model.isControlEnabled = true
        await model.saveNetwork(strings: strings)
        #expect(host.appsServer.requests.contains { $0.changesServer })
    }

    @Test func aStoppedAppIsNotAskedToRestart() async {
        let host = DashboardAppsPreviewFixtures.host()
        host.appsServer.apps["core_mosquitto"] = host.appsServer.apps["core_mosquitto"]?.merging(["state": "stopped"])
        let model = await model("core_mosquitto", host: host)
        model.output = "alsa_output.hdmi"
        await model.saveAudio(strings: strings)
        #expect(!model.isSuggestingRestart)
    }
}
#endif
