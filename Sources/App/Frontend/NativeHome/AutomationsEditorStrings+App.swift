import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Automations.Editor

extension AutomationsEditorStrings {
    /// The editors' own words in the user's language, from the app's translations.
    static var app: AutomationsEditorStrings {
        var strings = AutomationsEditorStrings()
        strings.save = Words.save
        strings.cancel = Words.cancel
        strings.delete = Words.delete
        strings.duplicate = Words.duplicate
        strings.rename = Words.rename
        strings.add = Words.add
        strings.enable = Words.enable
        strings.disable = Words.disable
        strings.ok = Words.ok
        strings.edit = Words.edit
        strings.createAutomation = Words.createAutomation
        strings.createScript = Words.createScript
        strings.createScene = Words.createScene
        strings.moveUp = Words.moveUp
        strings.moveDown = Words.moveDown
        strings.leave = Words.leave
        strings.stay = Words.stay
        strings.failed = Words.failed
        strings.newAutomation = Words.newAutomation
        strings.newScript = Words.newScript
        strings.missingName = Words.missingName
        strings.automationReadOnly = Words.automationReadOnly
        strings.scriptReadOnly = Words.scriptReadOnly
        strings.automationUnavailable = Words.automationUnavailable
        strings.scriptUnavailable = Words.scriptUnavailable
        strings.automationDisabled = Words.automationDisabled
        strings.automationNotEditable = Words.automationNotEditable
        strings.scriptNotEditable = Words.scriptNotEditable
        strings.deprecatedTitle = Words.deprecatedTitle
        strings.deprecatedDescription = Words.deprecatedDescription
        strings.automationConfirmTakeControl = Words.automationConfirmTakeControl
        strings.scriptConfirmTakeControl = Words.scriptConfirmTakeControl
        strings.yes = Words.yes
        strings.no = Words.no
        strings.showInfo = Words.showInfo
        strings.runActions = Words.runActions
        strings.runScript = Words.runScript
        strings.showTrace = Words.showTrace
        strings.changeMode = Words.changeMode
        strings.migrate = Words.migrate
        strings.takeControl = Words.takeControl
        strings.editYAML = Words.editYaml
        strings.editUI = Words.editUi
        strings.deleteAutomationTitle = Words.deleteAutomationTitle
        strings.deleteScriptTitle = Words.deleteScriptTitle
        strings.deleteText = { Words.deleteText($0) }
        strings.migrateAutomationTitle = Words.migrateAutomationTitle
        strings.migrateAutomationText = Words.migrateAutomationText
        strings.migrateScriptTitle = Words.migrateScriptTitle
        strings.migrateScriptText = Words.migrateScriptText
        strings.unsavedTitle = Words.unsavedTitle
        strings.useWebEditor = Words.useWebEditor
        strings.unsavedAutomationText = Words.unsavedAutomationText
        strings.unsavedScriptText = Words.unsavedScriptText
        strings.discard = Words.discard
        strings.alias = Words.alias
        strings.icon = Words.icon
        strings.descriptionLabel = Words.descriptionLabel
        strings.descriptionPlaceholder = Words.descriptionPlaceholder
        strings.modeLabel = Words.modeLabel
        strings.modes = [
            "single": Words.Modes.single,
            "restart": Words.Modes.restart,
            "queued": Words.Modes.queued,
            "parallel": Words.Modes.parallel,
        ]
        strings.modeDescriptions = [
            "single": Words.ModeDescriptions.single,
            "restart": Words.ModeDescriptions.restart,
            "queued": Words.ModeDescriptions.queued,
            "parallel": Words.ModeDescriptions.parallel,
        ]
        strings.maxQueued = Words.maxQueued
        strings.maxParallel = Words.maxParallel
        strings.triggersHeader = Words.triggersHeader
        strings.triggersDescription = Words.triggersDescription
        strings.conditionsHeader = Words.conditionsHeader
        strings.conditionsDescription = { Words.conditionsDescription($0) }
        strings.actionsHeader = Words.actionsHeader
        strings.actionsDescription = Words.actionsDescription
        strings.optional = Words.optional
        strings.sequenceHeader = Words.sequenceHeader
        strings.addTrigger = Words.addTrigger
        strings.addCondition = Words.addCondition
        strings.addAction = Words.addAction
        strings.blueprintHeader = Words.blueprintHeader
        strings.blueprintToUse = Words.blueprintToUse
        strings.noBlueprints = Words.noBlueprints
        strings.noInputs = Words.noInputs
        strings.fieldsHeader = Words.fieldsHeader
        strings.addField = Words.addField
        strings.fieldKey = Words.fieldKey
        strings.fieldName = Words.fieldName
        strings.fieldDescription = Words.fieldDescription
        strings.fieldRequired = Words.fieldRequired
        strings.fieldSelector = Words.fieldSelector
        strings.triggerId = Words.triggerId
        strings.continueOnError = Words.continueOnError
        strings.continueOnErrorDescription = Words.continueOnErrorDescription
        strings.disabled = Words.disabled
        strings.runAction = Words.runAction
        strings.runActionSuccess = Words.runActionSuccess
        strings.runActionError = Words.runActionError
        strings.testCondition = Words.testCondition
        strings.conditionPasses = Words.conditionPasses
        strings.conditionFails = Words.conditionFails
        strings.invalidCondition = Words.invalidCondition
        strings.invalidAction = Words.invalidAction
        strings.unsupportedTrigger = { Words.unsupportedTrigger($0) }
        strings.unsupportedCondition = { Words.unsupportedCondition($0) }
        strings.unsupportedAction = Words.unsupportedAction
        strings.invalidYAML = Words.invalidYaml
        strings.saveFailed = { Words.saveFailed($0) }
        strings.problemsFound = { count in
            count == 1 ? Words.ProblemsFound.one(count) : Words.ProblemsFound.other(count)
        }
        return strings
    }
}
