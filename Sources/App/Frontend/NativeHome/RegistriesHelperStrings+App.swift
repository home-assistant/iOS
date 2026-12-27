import HADashboardPanelsKit
import Shared

extension RegistriesHelperStrings {
    /// The helpers' forms' words in the user's language, from the app's translations.
    static var app: RegistriesHelperStrings {
        var strings = RegistriesHelperStrings()
        strings.typeName = { value in
            switch value {
            case .inputBoolean: FrontendStrings.uiPanelConfigHelpersTypesInputBoolean
            case .inputButton: FrontendStrings.uiPanelConfigHelpersTypesInputButton
            case .inputText: FrontendStrings.uiPanelConfigHelpersTypesInputText
            case .inputNumber: FrontendStrings.uiPanelConfigHelpersTypesInputNumber
            case .inputDatetime: FrontendStrings.uiPanelConfigHelpersTypesInputDatetime
            case .inputSelect: FrontendStrings.uiPanelConfigHelpersTypesInputSelect
            case .counter: FrontendStrings.uiPanelConfigHelpersTypesCounter
            case .timer: FrontendStrings.uiPanelConfigHelpersTypesTimer
            case .schedule: FrontendStrings.uiPanelConfigHelpersTypesSchedule
            }
        }
        strings.createPlatform = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigHelpersDialogCreatePlatform,
            ["platform": $0]
        ) }
        strings.create = FrontendStrings.uiPanelConfigHelpersDialogCreate
        strings.update = FrontendStrings.uiDialogsEntityRegistryEditorUpdate
        strings.delete = FrontendStrings.uiDialogsEntityRegistryEditorDelete
        strings.deleteConfirmTitle = FrontendStrings.uiPanelConfigHelpersPickerDeleteConfirmTitle
        strings.deleteConfirmText = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigHelpersPickerDeleteConfirmText,
            ["name": $0]
        ) }
        strings.deleteFailed = FrontendStrings.uiPanelConfigHelpersPickerDeleteFailed
        strings.platformNotLoaded = { FrontendStrings.format(
            FrontendStrings.uiDialogsHelperSettingsPlatformNotLoaded,
            ["platform": $0]
        ) }
        strings.yamlNotEditable = FrontendStrings.uiDialogsHelperSettingsYamlNotEditable
        strings.requiredError = FrontendStrings.uiDialogsHelperSettingsRequiredErrorMsg
        strings.errorSavingEntity = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigIntegrationsConfigFlowErrorSavingEntity,
            ["error": $0]
        ) }
        strings.entityNotFound = FrontendStrings.uiPanelLovelaceEditorHeadingBadgesEntityNotFound
        strings.confirmNew = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigIntegrationsConfirmNew,
            ["integration": $0]
        ) }
        strings.name = FrontendStrings.uiPanelConfigHelpersPickerHeadersName
        strings.icon = FrontendStrings.uiPanelConfigHelpersPickerHeadersIcon
        strings.moreOptions = FrontendStrings.uiDialogsRestartMoreOptions
        strings.area = FrontendStrings.uiComponentsAreaPickerArea
        strings.booleanInitial = FrontendStrings.uiDialogsHelperSettingsInputBooleanInitial
        strings.booleanInitialHelper = FrontendStrings.uiDialogsHelperSettingsInputBooleanInitialHelper
        strings.booleanRestore = FrontendStrings.uiDialogsHelperSettingsInputBooleanRestore
        strings.booleanTurnOn = FrontendStrings.uiDialogsHelperSettingsInputBooleanTurnOn
        strings.booleanTurnOff = FrontendStrings.uiDialogsHelperSettingsInputBooleanTurnOff
        strings.datetimeMode = FrontendStrings.uiDialogsHelperSettingsInputDatetimeMode
        strings.datetimeDate = FrontendStrings.uiDialogsHelperSettingsInputDatetimeDate
        strings.datetimeTime = FrontendStrings.uiPanelConfigHelpersDialogCategoriesTime
        strings.datetimeBoth = FrontendStrings.uiDialogsHelperSettingsInputDatetimeDatetime
        strings.textMin = FrontendStrings.uiDialogsHelperSettingsInputTextMin
        strings.textMax = FrontendStrings.uiDialogsHelperSettingsInputTextMax
        strings.textMode = FrontendStrings.uiDialogsHelperSettingsInputTextMode
        strings.textText = FrontendStrings.uiDialogsHelperSettingsInputTextText
        strings.textPassword = FrontendStrings.uiDialogsHelperSettingsInputTextPassword
        strings.textPattern = FrontendStrings.uiDialogsHelperSettingsInputTextPatternLabel
        strings.textPatternHelper = FrontendStrings.uiDialogsHelperSettingsInputTextPatternHelper
        strings.numberMin = FrontendStrings.uiDialogsHelperSettingsInputNumberMin
        strings.numberMax = FrontendStrings.uiDialogsHelperSettingsInputNumberMax
        strings.numberMode = FrontendStrings.uiDialogsHelperSettingsInputTextMode
        strings.numberBox = FrontendStrings.uiDialogsHelperSettingsInputNumberBox
        strings.numberSlider = FrontendStrings.uiDialogsHelperSettingsInputNumberSlider
        strings.numberStep = FrontendStrings.uiDialogsHelperSettingsInputNumberStep
        strings.numberUnit = FrontendStrings.uiDialogsHelperSettingsInputNumberUnitOfMeasurement
        strings.numberDeviceClass = FrontendStrings.uiComponentsDeviceClassPickerDeviceClass
        strings.selectOptions = FrontendStrings.uiDialogsHelperSettingsInputSelectOptions
        strings.selectAddOption = FrontendStrings.uiPanelConfigAutomationEditorActionsTypeChooseAddOption
        strings.selectRemoveOption = FrontendStrings.uiPanelConfigAutomationEditorActionsTypeChooseRemoveOption
        strings.selectAdd = FrontendStrings.uiDialogsHelperSettingsInputSelectAdd
        strings.selectDeleteTitle = FrontendStrings.uiPanelLovelaceCardsTodoListDeleteItem
        strings.selectDeletePrompt = FrontendStrings.uiComponentsTodoItemConfirmDeletePrompt
        strings.moveUp = FrontendStrings.uiCommonMoveUp
        strings.moveDown = FrontendStrings.uiCommonMoveDown
        strings.counterMinimum = FrontendStrings.uiDialogsHelperSettingsCounterMinimum
        strings.counterMaximum = FrontendStrings.uiDialogsHelperSettingsCounterMaximum
        strings.counterInitial = FrontendStrings.uiDialogsHelperSettingsCounterInitial
        strings.counterStep = FrontendStrings.uiDialogsHelperSettingsCounterStep
        strings.counterRestore = FrontendStrings.uiDialogsHelperSettingsCounterRestore
        strings.timerDuration = FrontendStrings.uiDialogsHelperSettingsTimerDuration
        strings.timerRestore = FrontendStrings.uiDialogsHelperSettingsTimerRestore
        strings.schedule = FrontendStrings.uiPanelConfigHelpersTypesSchedule
        strings.scheduleNewBlock = FrontendStrings.uiDialogsHelperSettingsScheduleNewBlock
        strings.scheduleEditBlock = FrontendStrings.uiDialogsHelperSettingsScheduleEditBlock
        strings.scheduleStart = FrontendStrings.uiDialogsHelperSettingsScheduleStart
        strings.scheduleEnd = FrontendStrings.uiDialogsHelperSettingsScheduleEnd
        strings.scheduleDays = FrontendStrings.uiDialogsHelperSettingsScheduleDays
        strings.scheduleData = FrontendStrings.uiDialogsHelperSettingsScheduleData
        strings.scheduleDataDescription = FrontendStrings.uiDialogsHelperSettingsScheduleDataDescription
        strings.scheduleBlockLabel = { FrontendStrings.format(
            FrontendStrings.uiDialogsHelperSettingsScheduleBlockLabel,
            ["day": $0, "from": $1, "to": $2]
        ) }
        strings.scheduleBlockLabelWithData = { FrontendStrings.format(
            FrontendStrings.uiDialogsHelperSettingsScheduleBlockLabelWithData,
            ["day": $0, "from": $1, "to": $2]
        ) }
        strings.scheduleDayOptions = { FrontendStrings.format(
            FrontendStrings.uiDialogsHelperSettingsScheduleDayOptions,
            ["day": $0]
        ) }
        strings.scheduleCopyDay = FrontendStrings.uiDialogsHelperSettingsScheduleCopyDay
        strings.scheduleClearDay = FrontendStrings.uiDialogsHelperSettingsScheduleClearDay
        strings.scheduleCopyDayTitle = { FrontendStrings.format(
            FrontendStrings.uiDialogsHelperSettingsScheduleCopyDayTitle,
            ["day": $0]
        ) }
        strings.scheduleCopyDayTo = FrontendStrings.uiDialogsHelperSettingsScheduleCopyDayTo
        strings.scheduleCopyDayReplace = FrontendStrings.uiDialogsHelperSettingsScheduleCopyDayReplace
        strings.scheduleErrorInvalidTime = FrontendStrings.uiDialogsHelperSettingsScheduleErrorInvalidTime
        strings.scheduleErrorEndBeforeStart = FrontendStrings.uiDialogsHelperSettingsScheduleErrorEndBeforeStart
        strings.scheduleErrorNoDays = FrontendStrings.uiDialogsHelperSettingsScheduleErrorNoDays
        strings.scheduleErrorOverlap = { FrontendStrings.format(
            FrontendStrings.uiDialogsHelperSettingsScheduleErrorOverlap,
            ["days": $0]
        ) }
        strings.scheduleErrorData = FrontendStrings.uiDialogsHelperSettingsScheduleErrorData
        strings.apply = FrontendStrings.uiCommonApply
        strings.copy = FrontendStrings.uiCommonCopy
        return strings
    }
}
