import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Registries.Devices

extension RegistriesDeviceStrings {
    /// A device's page's words in the user's language, from the app's translations.
    static var app: RegistriesDeviceStrings {
        var strings = RegistriesDeviceStrings()
        strings.editSettings = Words.editSettings
        strings.menu = Words.menu
        strings.enable = Words.enable
        strings.unnamedDevice = { Words.unnamedDevice($0) }
        strings.typeName = { $0 ? Words.TypeName.service : Words.TypeName.device }
        strings.downloadDiagnostics = Words.downloadDiagnostics
        strings.downloadDiagnosticsIntegration = { Words.downloadDiagnosticsIntegration($0) }
        strings.deleteDevice = Words.deleteDevice
        strings.deleteDeviceIntegration = { Words.deleteDeviceIntegration($0) }
        strings.confirmDeleteTitle = Words.confirmDeleteTitle
        strings.confirmDelete = Words.confirmDelete
        strings.confirmDeleteIntegration = { Words.confirmDeleteIntegration($0) }
        strings.errorDelete = Words.errorDelete
        strings.linkedDevicesHeading = Words.linkedDevicesHeading
        strings.linkedDevicesDescription = Words.linkedDevicesDescription
        strings.name = Words.name
        strings.update = Words.update
        strings.unknownError = Words.unknownError
        strings.enabledLabel = { Words.enabledLabel($0) }
        strings.enabledCause = { Words.enabledCause($0, $1) }
        strings.enabledDescription = Words.enabledDescription
        strings.disabledBy = { value in
            switch value {
            case .user: Words.DisabledBy.user
            case .integration: Words.DisabledBy.integration
            case .configEntry: Words.DisabledBy.configEntry
            case .device: Words.DisabledBy.device
            case .hass, .unknown: value.rawValue
            }
        }
        strings.confirmDisableEntryTitle = Words.confirmDisableEntryTitle
        strings.confirmDisableEntryMessage = { Words.confirmDisableEntryMessage($0) }
        strings.yes = Words.yes
        strings.no = Words.no
        strings.updateDeviceError = Words.updateDeviceError
        strings.addTo = Words.addTo
        strings.addToTitle = { Words.addToTitle($0) }
        strings.automationsHeading = Words.automationsHeading
        strings.scriptsHeading = Words.scriptsHeading
        strings.scenesHeading = Words.scenesHeading
        strings.addToOption = { value in
            switch value {
            case .automationTrigger: Words.AddToOption.automationTrigger
            case .automationCondition: Words.AddToOption.automationCondition
            case .automationAction, .scriptAction: Words.AddToOption.automationAction
            case .scene: Words.AddToOption.scene
            }
        }
        strings.noAutomations = { value in
            switch value {
            case .trigger: Words.NoAutomations.trigger
            case .condition: Words.NoAutomations.condition
            case .action: Words.NoAutomations.action
            }
        }
        strings.unknownEntity = Words.unknownEntity
        strings.addDevice = Words.addDevice
        strings.relatedHeading = Words.relatedHeading
        strings.relatedNone = { Words.relatedNone($0) }
        return strings
    }
}
