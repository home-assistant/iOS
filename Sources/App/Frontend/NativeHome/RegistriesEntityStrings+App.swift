import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Registries.Entities

extension RegistriesEntityStrings {
    /// An entity's settings' words in the user's language, from the app's translations.
    static var app: RegistriesEntityStrings {
        var strings = RegistriesEntityStrings()
        strings.settings = FrontendStrings.uiDialogsEntityRegistrySettings
        strings.noUniqueId = { FrontendStrings.format(
            FrontendStrings.uiDialogsEntityRegistryNoUniqueId,
            ["entity_id": $0, "faq_link": $1]
        ) }
        strings.faq = FrontendStrings.uiDialogsEntityRegistryFaq
        strings.name = FrontendStrings.uiDialogsEntityRegistryEditorName
        strings.mainEntity = { FrontendStrings.format(
            FrontendStrings.uiDialogsEntityRegistryEditorMainEntity,
            ["device": $0]
        ) }
        strings.mainEntityDescription = FrontendStrings.uiDialogsEntityRegistryEditorMainEntityDescription
        strings.restoreName = FrontendStrings.uiDialogsEntityRegistryEditorRestoreName
        strings.icon = FrontendStrings.uiDialogsEntityRegistryEditorIcon
        strings.defaultCode = FrontendStrings.uiDialogsEntityRegistryEditorDefaultCode
        strings.defaultCodeError = FrontendStrings.uiDialogsEntityRegistryEditorDefaultCodeError
        strings.calendarColor = FrontendStrings.uiDialogsEntityRegistryEditorCalendarColor
        strings.associatedZone = FrontendStrings.uiDialogsEntityRegistryEditorAssociatedZone
        strings.entityId = FrontendStrings.uiDialogsEntityRegistryEditorEntityId
        strings.restoreEntityId = FrontendStrings.uiDialogsEntityRegistryEditorRestoreEntityId
        strings.unitOfMeasurement = FrontendStrings.uiDialogsEntityRegistryEditorUnitOfMeasurement
        strings.precision = FrontendStrings.uiDialogsEntityRegistryEditorPrecision
        strings.precisionDefault = { FrontendStrings.format(
            FrontendStrings.uiDialogsEntityRegistryEditorPrecisionDefault,
            ["value": $0]
        ) }
        strings.showAs = FrontendStrings.uiDialogsEntityRegistryEditorDeviceClass
        strings.type = FrontendStrings.uiDialogsEntityRegistryEditorType
        strings.typeDefault = { FrontendStrings.format(
            FrontendStrings.uiDialogsEntityRegistryEditorTypeDefault,
            ["type": $0]
        ) }
        strings.domainName = { domain in
            switch Domain(rawValue: domain) {
            case .binarySensor: Words.DomainName.binarySensor
            case .cover: Words.DomainName.cover
            case .switch: Words.DomainName.switch
            default: domain
            }
        }
        strings.unavailable = FrontendStrings.uiDialogsEntityRegistryEditorUnavailable
        strings.enabledLabel = FrontendStrings.uiDialogsEntityRegistryEditorEnabledLabel
        strings.enabledCause = { FrontendStrings.format(
            FrontendStrings.uiDialogsEntityRegistryEditorEnabledCause,
            ["cause": $0]
        ) }
        strings.visibleLabel = FrontendStrings.uiDialogsEntityRegistryEditorVisibleLabel
        strings.hiddenCause = { FrontendStrings.format(
            FrontendStrings.uiDialogsEntityRegistryEditorHiddenCause,
            ["cause": $0]
        ) }
        strings.deviceDisabled = FrontendStrings.uiDialogsEntityRegistryEditorDeviceDisabled
        strings.entityDisabled = FrontendStrings.uiDialogsEntityRegistryEditorEntityDisabled
        strings.enableEntity = FrontendStrings.uiDialogsEntityRegistryEditorEnableEntity
        strings.enabledDescription = FrontendStrings.uiDialogsEntityRegistryEditorEnabledDescription
        strings.enabledDelayConfirm = { FrontendStrings.format(
            FrontendStrings.uiDialogsEntityRegistryEditorEnabledDelayConfirm,
            ["delay": $0]
        ) }
        strings.enabledRestartConfirm = FrontendStrings.uiDialogsEntityRegistryEditorEnabledRestartConfirm
        strings.hiddenExplanation = FrontendStrings.uiDialogsEntityRegistryEditorHiddenExplanation
        strings.delete = FrontendStrings.uiDialogsEntityRegistryEditorDelete
        strings.confirmDeleteTitle = FrontendStrings.uiDialogsEntityRegistryEditorConfirmDeleteTitle
        strings.confirmDelete = { FrontendStrings.format(
            FrontendStrings.uiDialogsEntityRegistryEditorConfirmDelete,
            ["entity_name": $0]
        ) }
        strings.confirmDeleteRelated = { FrontendStrings.format(
            FrontendStrings.uiDialogsEntityRegistryEditorConfirmDeleteRelated,
            ["items": $0]
        ) }
        strings.confirmDeleteCount = { domain, count in
            switch domain {
            case .automation:
                FrontendStrings.format(
                    FrontendStrings.uiDialogsEntityRegistryEditorConfirmDeleteCountAutomation,
                    ["count": count]
                )
            case .script:
                FrontendStrings.format(
                    FrontendStrings.uiDialogsEntityRegistryEditorConfirmDeleteCountScript,
                    ["count": count]
                )
            case .group:
                FrontendStrings.format(
                    FrontendStrings.uiDialogsEntityRegistryEditorConfirmDeleteCountGroup,
                    ["count": count]
                )
            case .scene:
                FrontendStrings.format(
                    FrontendStrings.uiDialogsEntityRegistryEditorConfirmDeleteCountScene,
                    ["count": count]
                )
            case .unknown: ""
            }
        }
        strings.update = FrontendStrings.uiDialogsEntityRegistryEditorUpdate
        strings.useDeviceArea = FrontendStrings.uiDialogsEntityRegistryEditorUseDeviceArea
        strings.useDeviceAreaConfirmTitle = FrontendStrings.uiDialogsEntityRegistryEditorUseDeviceAreaConfirmTitle
        strings.useDeviceAreaConfirmText = { FrontendStrings.format(
            FrontendStrings.uiDialogsEntityRegistryEditorUseDeviceAreaConfirmText,
            ["area": $0]
        ) }
        strings.useDeviceAreaRequired = { FrontendStrings.format(
            FrontendStrings.uiDialogsEntityRegistryEditorUseDeviceAreaRequired,
            ["link": $0]
        ) }
        strings.changeDeviceSettings = { FrontendStrings.format(
            FrontendStrings.uiDialogsEntityRegistryEditorChangeDeviceSettings,
            ["link": $0]
        ) }
        strings.changeDeviceAreaLink = FrontendStrings.uiDialogsEntityRegistryEditorChangeDeviceAreaLink
        strings.changeDeviceNameLink = FrontendStrings.uiDialogsEntityRegistryEditorChangeDeviceNameLink
        strings.openDeviceSettings = FrontendStrings.uiDialogsEntityRegistryEditorOpenDeviceSettings
        strings.configureState = { FrontendStrings.format(
            FrontendStrings.uiDialogsEntityRegistryEditorConfigureState,
            ["integration": $0]
        ) }
        strings.configureStateSecondary = { FrontendStrings.format(
            FrontendStrings.uiDialogsEntityRegistryEditorConfigureStateSecondary,
            ["integration": $0]
        ) }
        strings.voiceAssistants = FrontendStrings.uiPanelConfigDashboardVoiceAssistantsMain
        strings.noAliases = FrontendStrings.uiDialogsEntityRegistryEditorNoAliases
        strings.disabledByName = { value in
            switch value {
            case .user: FrontendStrings.uiPanelConfigToolsTabsActionHistoryUser
            case .integration: FrontendStrings.uiPanelConfigEntitiesPickerHeadersIntegration
            case .configEntry: FrontendStrings.configEntryDisabledByConfigEntry
            case .device: FrontendStrings.uiPanelConfigEntitiesPickerHeadersDevice
            case .hass, .unknown: value.rawValue
            }
        }
        strings.hiddenByName = { value in
            switch value {
            case .user: FrontendStrings.uiPanelConfigToolsTabsActionHistoryUser
            case .integration: FrontendStrings.uiPanelConfigEntitiesPickerHeadersIntegration
            case .device: FrontendStrings.uiPanelConfigEntitiesPickerHeadersDevice
            case .unknown: value.rawValue
            }
        }
        strings.unnamedEntity = FrontendStrings.uiPanelConfigEntitiesPickerUnnamedEntity
        strings.exposeHeader = FrontendStrings.uiDialogsVoiceSettingsExposeHeader
        strings.aliasesHeader = FrontendStrings.uiDialogsVoiceSettingsAliasesHeader
        strings.aliasesDescription = FrontendStrings.uiDialogsVoiceSettingsAliasesDescription
        strings.aliasesDescriptionAssist = FrontendStrings.uiDialogsVoiceSettingsAliasesDescriptionAssist
        strings.aliasesDescriptionAlexa = FrontendStrings.uiDialogsVoiceSettingsAliasesDescriptionAlexa
        strings.aliasesDescriptionGoogle = FrontendStrings.uiDialogsVoiceSettingsAliasesDescriptionGoogle
        strings.aliasesNoUniqueId = { FrontendStrings.format(
            FrontendStrings.uiDialogsVoiceSettingsAliasesNoUniqueId,
            ["faq_link": $0]
        ) }
        strings.entityNameAliasDescription = FrontendStrings.uiDialogsVoiceSettingsEntityNameAliasDescription
        strings.aliasLabel = FrontendStrings.uiDialogsAliasesLabel
        strings.aliasRemove = FrontendStrings.uiDialogsAliasesRemove
        strings.aliasesNone = FrontendStrings.uiDialogsAliasesNoAliases
        strings.assistantName = { value in
            switch value {
            case .assist: FrontendStrings.uiPanelConfigCloudAccountAssistCardTitle
            case .alexa: FrontendStrings.uiPanelConfigCloudAccountOnboardingAlexaName
            case .googleAssistant: FrontendStrings.uiPanelConfigCloudAccountOnboardingGoogleName
            case .unknown: value.rawValue
            }
        }
        return strings
    }
}
