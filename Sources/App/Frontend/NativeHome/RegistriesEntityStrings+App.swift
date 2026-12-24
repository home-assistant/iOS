import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Registries.Entities

extension RegistriesEntityStrings {
    /// An entity's settings' words in the user's language, from the app's translations.
    static var app: RegistriesEntityStrings {
        var strings = RegistriesEntityStrings()
        strings.settings = Words.settings
        strings.noUniqueId = { Words.noUniqueId($0, $1) }
        strings.faq = Words.faq
        strings.name = Words.name
        strings.mainEntity = { Words.mainEntity($0) }
        strings.mainEntityDescription = Words.mainEntityDescription
        strings.restoreName = Words.restoreName
        strings.icon = Words.icon
        strings.defaultCode = Words.defaultCode
        strings.defaultCodeError = Words.defaultCodeError
        strings.calendarColor = Words.calendarColor
        strings.associatedZone = Words.associatedZone
        strings.entityId = Words.entityId
        strings.restoreEntityId = Words.restoreEntityId
        strings.unitOfMeasurement = Words.unitOfMeasurement
        strings.precision = Words.precision
        strings.precisionDefault = { Words.precisionDefault($0) }
        strings.showAs = Words.showAs
        strings.type = Words.type
        strings.typeDefault = { Words.typeDefault($0) }
        strings.domainName = { domain in
            switch Domain(rawValue: domain) {
            case .binarySensor: Words.DomainName.binarySensor
            case .cover: Words.DomainName.cover
            case .switch: Words.DomainName.switch
            default: domain
            }
        }
        strings.unavailable = Words.unavailable
        strings.enabledLabel = Words.enabledLabel
        strings.enabledCause = { Words.enabledCause($0) }
        strings.visibleLabel = Words.visibleLabel
        strings.hiddenCause = { Words.hiddenCause($0) }
        strings.deviceDisabled = Words.deviceDisabled
        strings.entityDisabled = Words.entityDisabled
        strings.enableEntity = Words.enableEntity
        strings.enabledDescription = Words.enabledDescription
        strings.enabledDelayConfirm = { Words.enabledDelayConfirm($0) }
        strings.enabledRestartConfirm = Words.enabledRestartConfirm
        strings.hiddenExplanation = Words.hiddenExplanation
        strings.delete = Words.delete
        strings.confirmDeleteTitle = Words.confirmDeleteTitle
        strings.confirmDelete = { Words.confirmDelete($0) }
        strings.confirmDeleteRelated = { Words.confirmDeleteRelated($0) }
        strings.confirmDeleteCount = { domain, count in
            switch domain {
            case .automation:
                count == 1
                    ? Words.ConfirmDeleteCount.Automation.one(count)
                    : Words.ConfirmDeleteCount.Automation.other(count)
            case .script:
                count == 1
                    ? Words.ConfirmDeleteCount.Script.one(count)
                    : Words.ConfirmDeleteCount.Script.other(count)
            case .group:
                count == 1
                    ? Words.ConfirmDeleteCount.Group.one(count)
                    : Words.ConfirmDeleteCount.Group.other(count)
            case .scene:
                count == 1
                    ? Words.ConfirmDeleteCount.Scene.one(count)
                    : Words.ConfirmDeleteCount.Scene.other(count)
            case .unknown: ""
            }
        }
        strings.update = Words.update
        strings.useDeviceArea = Words.useDeviceArea
        strings.useDeviceAreaConfirmTitle = Words.useDeviceAreaConfirmTitle
        strings.useDeviceAreaConfirmText = { Words.useDeviceAreaConfirmText($0) }
        strings.useDeviceAreaRequired = { Words.useDeviceAreaRequired($0) }
        strings.changeDeviceSettings = { Words.changeDeviceSettings($0) }
        strings.changeDeviceAreaLink = Words.changeDeviceAreaLink
        strings.changeDeviceNameLink = Words.changeDeviceNameLink
        strings.openDeviceSettings = Words.openDeviceSettings
        strings.configureState = { Words.configureState($0) }
        strings.configureStateSecondary = { Words.configureStateSecondary($0) }
        strings.voiceAssistants = Words.voiceAssistants
        strings.noAliases = Words.noAliases
        strings.disabledByName = { value in
            switch value {
            case .user: Words.DisabledByName.user
            case .integration: Words.DisabledByName.integration
            case .configEntry: Words.DisabledByName.configEntry
            case .device: Words.DisabledByName.device
            case .hass, .unknown: value.rawValue
            }
        }
        strings.hiddenByName = { value in
            switch value {
            case .user: Words.HiddenByName.user
            case .integration: Words.HiddenByName.integration
            case .device: Words.HiddenByName.device
            case .unknown: value.rawValue
            }
        }
        strings.unnamedEntity = Words.unnamedEntity
        strings.exposeHeader = Words.exposeHeader
        strings.aliasesHeader = Words.aliasesHeader
        strings.aliasesDescription = Words.aliasesDescription
        strings.aliasesDescriptionAssist = Words.aliasesDescriptionAssist
        strings.aliasesDescriptionAlexa = Words.aliasesDescriptionAlexa
        strings.aliasesDescriptionGoogle = Words.aliasesDescriptionGoogle
        strings.aliasesNoUniqueId = { Words.aliasesNoUniqueId($0) }
        strings.entityNameAliasDescription = Words.entityNameAliasDescription
        strings.aliasLabel = Words.aliasLabel
        strings.aliasRemove = Words.aliasRemove
        strings.aliasesNone = Words.aliasesNone
        strings.assistantName = { value in
            switch value {
            case .assist: Words.AssistantName.assist
            case .alexa: Words.AssistantName.alexa
            case .googleAssistant: Words.AssistantName.googleAssistant
            case .unknown: value.rawValue
            }
        }
        return strings
    }
}
