import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Registries.Helpers

extension RegistriesHelperStrings {
    /// The helpers' forms' words in the user's language, from the app's translations.
    static var app: RegistriesHelperStrings {
        var strings = RegistriesHelperStrings()
        strings.typeName = { value in
            switch value {
            case .inputBoolean: Words.TypeName.inputBoolean
            case .inputButton: Words.TypeName.inputButton
            case .inputText: Words.TypeName.inputText
            case .inputNumber: Words.TypeName.inputNumber
            case .inputDatetime: Words.TypeName.inputDatetime
            case .inputSelect: Words.TypeName.inputSelect
            case .counter: Words.TypeName.counter
            case .timer: Words.TypeName.timer
            case .schedule: Words.TypeName.schedule
            }
        }
        strings.createPlatform = { Words.createPlatform($0) }
        strings.create = Words.create
        strings.update = Words.update
        strings.delete = Words.delete
        strings.deleteConfirmTitle = Words.deleteConfirmTitle
        strings.deleteConfirmText = { Words.deleteConfirmText($0) }
        strings.deleteFailed = Words.deleteFailed
        strings.platformNotLoaded = { Words.platformNotLoaded($0) }
        strings.yamlNotEditable = Words.yamlNotEditable
        strings.requiredError = Words.requiredError
        strings.errorSavingEntity = { Words.errorSavingEntity($0) }
        strings.entityNotFound = Words.entityNotFound
        strings.confirmNew = { Words.confirmNew($0) }
        strings.name = Words.name
        strings.icon = Words.icon
        strings.moreOptions = Words.moreOptions
        strings.area = Words.area
        strings.booleanInitial = Words.booleanInitial
        strings.booleanInitialHelper = Words.booleanInitialHelper
        strings.booleanRestore = Words.booleanRestore
        strings.booleanTurnOn = Words.booleanTurnOn
        strings.booleanTurnOff = Words.booleanTurnOff
        strings.datetimeMode = Words.datetimeMode
        strings.datetimeDate = Words.datetimeDate
        strings.datetimeTime = Words.datetimeTime
        strings.datetimeBoth = Words.datetimeBoth
        strings.textMin = Words.textMin
        strings.textMax = Words.textMax
        strings.textMode = Words.textMode
        strings.textText = Words.textText
        strings.textPassword = Words.textPassword
        strings.textPattern = Words.textPattern
        strings.textPatternHelper = Words.textPatternHelper
        strings.numberMin = Words.numberMin
        strings.numberMax = Words.numberMax
        strings.numberMode = Words.numberMode
        strings.numberBox = Words.numberBox
        strings.numberSlider = Words.numberSlider
        strings.numberStep = Words.numberStep
        strings.numberUnit = Words.numberUnit
        strings.numberDeviceClass = Words.numberDeviceClass
        strings.selectOptions = Words.selectOptions
        strings.selectAddOption = Words.selectAddOption
        strings.selectRemoveOption = Words.selectRemoveOption
        strings.selectAdd = Words.selectAdd
        strings.selectDeleteTitle = Words.selectDeleteTitle
        strings.selectDeletePrompt = Words.selectDeletePrompt
        strings.moveUp = Words.moveUp
        strings.moveDown = Words.moveDown
        strings.counterMinimum = Words.counterMinimum
        strings.counterMaximum = Words.counterMaximum
        strings.counterInitial = Words.counterInitial
        strings.counterStep = Words.counterStep
        strings.counterRestore = Words.counterRestore
        strings.timerDuration = Words.timerDuration
        strings.timerRestore = Words.timerRestore
        strings.schedule = Words.schedule
        strings.scheduleNewBlock = Words.scheduleNewBlock
        strings.scheduleEditBlock = Words.scheduleEditBlock
        strings.scheduleStart = Words.scheduleStart
        strings.scheduleEnd = Words.scheduleEnd
        strings.scheduleDays = Words.scheduleDays
        strings.scheduleData = Words.scheduleData
        strings.scheduleDataDescription = Words.scheduleDataDescription
        strings.scheduleBlockLabel = { Words.scheduleBlockLabel($0, $1, $2) }
        strings.scheduleBlockLabelWithData = { Words.scheduleBlockLabelWithData($0, $1, $2) }
        strings.scheduleDayOptions = { Words.scheduleDayOptions($0) }
        strings.scheduleCopyDay = Words.scheduleCopyDay
        strings.scheduleClearDay = Words.scheduleClearDay
        strings.scheduleCopyDayTitle = { Words.scheduleCopyDayTitle($0) }
        strings.scheduleCopyDayTo = Words.scheduleCopyDayTo
        strings.scheduleCopyDayReplace = Words.scheduleCopyDayReplace
        strings.scheduleErrorInvalidTime = Words.scheduleErrorInvalidTime
        strings.scheduleErrorEndBeforeStart = Words.scheduleErrorEndBeforeStart
        strings.scheduleErrorNoDays = Words.scheduleErrorNoDays
        strings.scheduleErrorOverlap = { Words.scheduleErrorOverlap($0) }
        strings.scheduleErrorData = Words.scheduleErrorData
        strings.apply = Words.apply
        strings.copy = Words.copy
        return strings
    }
}
