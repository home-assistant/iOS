import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// The device, integration, application credentials, helper and entity pages of the registries'
/// slice the snapshot tests draw, on the fixture host, once each has read what it shows.
enum RegistriesDialogsSnapshotPage: String, CaseIterable {
    case device
    case deviceEdit
    case deviceAddTo
    case deviceAutomations
    case integration
    case systemOptions
    case applicationCredentials
    case addApplicationCredential
    case helperToggle
    case helperButton
    case helperDateTime
    case helperNumber
    case helperSelect
    case helperText
    case helperCounter
    case helperTimer
    case helperSchedule
    case helperEdit
    case entitySettings
    case sensorSettings
    case entityVoice
    case entityLabels
    /// The entity settings as the app pushes them by address: the stack's back button, no "Cancel".
    case entitySettingsPushed

    /// Taller than a phone for the long forms, so the whole of them is drawn.
    var size: CGSize {
        switch self {
        case .entitySettings, .entitySettingsPushed, .sensorSettings, .helperSchedule, .helperNumber, .helperEdit,
             .device:
            CGSize(width: 402, height: 1500)
        default:
            PanelSnapshotRenderer.phone
        }
    }

    // One switch from a page's name to its view.
    @MainActor
    @ViewBuilder
    func view() -> some View {
        let host = DashboardRegistriesPreviewHost()
        let device = ConfigDevice(
            id: "ceiling_light",
            name: "Hue color lamp 1",
            nameByUser: "Ceiling light",
            areaId: "living_room",
            labels: ["energy_saving"]
        )
        NavigationStack {
            switch self {
            case .device:
                RegistriesDevicePage(host: host, deviceId: "ceiling_light")
            case .deviceEdit:
                RegistriesDeviceEditPage(host: host, device: device)
            case .deviceAddTo:
                RegistriesDeviceAddToPage(
                    host: host,
                    device: device,
                    entities: [ConfigEntity(entityId: "light.ceiling", platform: "hue")],
                    words: RegistriesPreviewFixtures.deviceAutomationWords
                )
            case .deviceAutomations:
                RegistriesDeviceAutomationsPage(
                    host: host,
                    device: device,
                    option: .automationAction,
                    words: RegistriesPreviewFixtures.deviceAutomationWords
                )
            case .integration:
                RegistriesIntegrationPage(host: host, domain: "hue")
            case .systemOptions:
                RegistriesConfigEntrySystemOptionsPage(
                    host: host,
                    details: RegistriesConfigEntryDetails(
                        entry: ConfigEntry(entryId: "hue", domain: "hue", title: "Hue Bridge"),
                        disablesPolling: true
                    )
                )
            case .applicationCredentials:
                RegistriesApplicationCredentialsPage(host: host)
            case .addApplicationCredential:
                RegistriesApplicationCredentialAddPage(host: host, words: RegistriesPreviewFixtures.credentialWords)
            case .helperToggle:
                RegistriesHelperFormPage(host: host, domain: .inputBoolean)
            case .helperButton:
                RegistriesHelperFormPage(host: host, domain: .inputButton)
            case .helperDateTime:
                RegistriesHelperFormPage(host: host, domain: .inputDatetime)
            case .helperNumber:
                RegistriesHelperFormPage(host: host, domain: .inputNumber)
            case .helperSelect:
                RegistriesHelperFormPage(host: host, domain: .inputSelect)
            case .helperText:
                RegistriesHelperFormPage(host: host, domain: .inputText)
            case .helperCounter:
                RegistriesHelperFormPage(host: host, domain: .counter)
            case .helperTimer:
                RegistriesHelperFormPage(host: host, domain: .timer)
            case .helperSchedule:
                RegistriesHelperFormPage(host: host, domain: .schedule)
            case .helperEdit:
                RegistriesHelperFormPage(
                    host: DashboardRegistriesPreviewHost(context: RegistriesPreviewFixtures.helpersContext),
                    domain: .inputNumber,
                    entityId: "input_number.target_temperature"
                )
            case .entitySettings:
                RegistriesEntitySettingsPage(host: host, entityId: "lock.front_door")
            case .sensorSettings:
                RegistriesEntitySettingsPage(host: host, entityId: "sensor.living_room_temperature")
            case .entityVoice:
                RegistriesEntityVoicePage(host: host, entityId: "light.ceiling")
            case .entityLabels:
                RegistriesEntityLabelsPage(host: host, entityId: "lock.front_door")
            case .entitySettingsPushed:
                RegistriesRouteView(route: .entitySettings(entityId: "lock.front_door"), host: host)
            }
        }
        .environmentObject(host.context)
    }
}
