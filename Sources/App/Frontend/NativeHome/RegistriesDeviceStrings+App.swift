import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Registries.Devices

extension RegistriesDeviceStrings {
    /// A device's page's words in the user's language, from the app's translations.
    static var app: RegistriesDeviceStrings {
        var strings = RegistriesDeviceStrings()
        strings.editSettings = FrontendStrings.uiPanelConfigDevicesEditSettings
        strings.menu = FrontendStrings.uiCommonMenu
        strings.enable = FrontendStrings.uiCommonEnable
        strings
            .unnamedDevice = { FrontendStrings.format(FrontendStrings.uiPanelConfigDevicesUnnamedDevice, ["type": $0]) }
        strings
            .typeName = {
                $0 ? FrontendStrings.uiPanelConfigDevicesTypeService : FrontendStrings.uiPanelConfigDevicesTypeDevice
            }
        strings.downloadDiagnostics = FrontendStrings.uiPanelConfigDevicesDownloadDiagnostics
        strings.downloadDiagnosticsIntegration = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigDevicesDownloadDiagnosticsIntegration,
            ["integration": $0]
        ) }
        strings.deleteDevice = FrontendStrings.uiPanelConfigDevicesDeleteDevice
        strings.deleteDeviceIntegration = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigDevicesDeleteDeviceIntegration,
            ["integration": $0]
        ) }
        strings.confirmDeleteTitle = FrontendStrings.uiPanelConfigDevicesConfirmDeleteTitle
        strings.confirmDelete = FrontendStrings.uiPanelConfigDevicesConfirmDelete
        strings.confirmDeleteIntegration = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigDevicesConfirmDeleteIntegration,
            ["integration": $0]
        ) }
        strings.errorDelete = FrontendStrings.uiPanelConfigDevicesErrorDelete
        strings.linkedDevicesHeading = FrontendStrings.uiPanelConfigDevicesLinkedDevicesHeading
        strings.linkedDevicesDescription = FrontendStrings.uiPanelConfigDevicesLinkedDevicesDescription
        strings.name = FrontendStrings.uiPanelConfigDevicesName
        strings.update = FrontendStrings.uiPanelConfigDevicesUpdate
        strings.unknownError = FrontendStrings.uiPanelConfigDevicesUnknownError
        strings
            .enabledLabel = { FrontendStrings.format(FrontendStrings.uiPanelConfigDevicesEnabledLabel, ["type": $0]) }
        strings.enabledCause = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigDevicesEnabledCause,
            ["type": $0, "cause": $1]
        ) }
        strings.enabledDescription = FrontendStrings.uiPanelConfigDevicesEnabledDescription
        strings.disabledBy = { value in
            switch value {
            case .user: FrontendStrings.uiPanelConfigToolsTabsActionHistoryUser
            case .integration: FrontendStrings.uiPanelConfigDevicesDataTableIntegration
            case .configEntry: FrontendStrings.configEntryDisabledByConfigEntry
            case .device: FrontendStrings.uiPanelConfigDevicesDataTableDevice
            case .hass, .unknown: value.rawValue
            }
        }
        strings.confirmDisableEntryTitle = FrontendStrings.uiPanelConfigDevicesConfirmDisableConfigEntryTitle
        strings.confirmDisableEntryMessage = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigDevicesConfirmDisableConfigEntryMessage,
            ["name": $0]
        ) }
        strings.yes = FrontendStrings.uiCommonYes
        strings.no = FrontendStrings.uiCommonNo
        strings.updateDeviceError = FrontendStrings.uiPanelConfigDevicesUpdateDeviceError
        strings.addTo = FrontendStrings.uiDialogsMoreInfoControlAddToItem
        strings
            .addToTitle = { FrontendStrings.format(FrontendStrings.uiDialogsMoreInfoControlAddToTitle, ["target": $0]) }
        strings.automationsHeading = FrontendStrings.uiPanelConfigDevicesAutomationAutomationsHeading
        strings.scriptsHeading = FrontendStrings.uiPanelConfigDevicesScriptScriptsHeading
        strings.scenesHeading = FrontendStrings.uiPanelConfigDevicesSceneScenesHeading
        strings.addToOption = { value in
            switch value {
            case .automationTrigger: FrontendStrings.uiDialogsMoreInfoControlAddToActionOptionsAutomationTrigger
            case .automationCondition: FrontendStrings.uiDialogsMoreInfoControlAddToActionOptionsAutomationCondition
            case .automationAction,
                 .scriptAction: FrontendStrings.uiDialogsMoreInfoControlAddToActionOptionsAutomationAction
            case .scene: FrontendStrings.uiDialogsMoreInfoControlAddToActionOptionsScene
            }
        }
        strings.noAutomations = { value in
            switch value {
            case .trigger: FrontendStrings.uiPanelConfigDevicesAutomationTriggersNoTriggers
            case .condition: FrontendStrings.uiPanelConfigDevicesAutomationConditionsNoConditions
            case .action: FrontendStrings.uiPanelConfigDevicesAutomationActionsNoActions
            }
        }
        strings.unknownEntity = FrontendStrings.uiPanelConfigAutomationEditorUnknownEntity
        strings.addDevice = FrontendStrings.uiPanelConfigDevicesAddDevice
        strings.relatedHeading = FrontendStrings.uiPanelConfigDevicesAutomationRelatedHeading
        strings.relatedNone = { Words.relatedNone($0) }
        return strings
    }
}
