import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Automations.Editor

extension AutomationsEditorStrings {
    /// The editors' own words in the user's language, from the app's translations.
    static var app: AutomationsEditorStrings {
        var strings = AutomationsEditorStrings()
        strings.save = FrontendStrings.uiPanelConfigSceneEditorSave
        strings.cancel = FrontendStrings.uiPanelConfigCloudLoginCancel
        strings.delete = FrontendStrings.uiPanelConfigAreasEditorDelete
        strings.duplicate = FrontendStrings.uiCommonDuplicate
        strings.rename = FrontendStrings.uiCommonRename
        strings.add = FrontendStrings.uiPanelConfigApplicationCredentialsEditorAdd
        strings.enable = FrontendStrings.uiPanelConfigAutomationEditorActionsEnable
        strings.disable = FrontendStrings.uiCommonDisable
        strings.ok = FrontendStrings.uiCommonOk
        strings.edit = FrontendStrings.uiCommonEdit
        strings.createAutomation = FrontendStrings.uiPanelConfigAutomationPickerAddAutomation
        strings.createScript = FrontendStrings.uiPanelConfigBlueprintOverviewCreateScript
        strings.createScene = FrontendStrings.uiPanelConfigScenePickerAddScene
        strings.moveUp = FrontendStrings.uiCommonMoveUp
        strings.moveDown = FrontendStrings.uiCommonMoveDown
        strings.leave = FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeZoneLeave
        strings.stay = FrontendStrings.uiCommonStay
        strings.failed = Words.failed
        strings.newAutomation = FrontendStrings.uiPanelConfigAutomationEditorDefaultName
        strings.newScript = FrontendStrings.uiPanelConfigScriptEditorDefaultName
        strings.missingName = FrontendStrings.uiPanelConfigAutomationEditorMissingName
        strings.automationReadOnly = FrontendStrings.uiPanelConfigAutomationEditorReadOnly
        strings.scriptReadOnly = FrontendStrings.uiPanelConfigScriptEditorReadOnly
        strings.automationUnavailable = FrontendStrings.uiPanelConfigAutomationEditorUnavailable
        strings.scriptUnavailable = FrontendStrings.uiPanelConfigScriptEditorUnavailable
        strings.automationDisabled = FrontendStrings.uiPanelConfigAutomationEditorDisabled
        strings.automationNotEditable = FrontendStrings.uiPanelConfigAutomationEditorLoadErrorNotEditable
        strings.scriptNotEditable = FrontendStrings.uiPanelConfigScriptEditorLoadErrorNotEditable
        strings.deprecatedTitle = FrontendStrings.uiPanelConfigAutomationEditorDeprecatedMigratedTitle
        strings.deprecatedDescription = FrontendStrings.uiPanelConfigAutomationEditorDeprecatedMigratedDescription
        strings.automationConfirmTakeControl = FrontendStrings.uiPanelConfigAutomationEditorConfirmTakeControl
        strings.scriptConfirmTakeControl = FrontendStrings.uiPanelConfigScriptEditorConfirmTakeControl
        strings.yes = FrontendStrings.uiCommonYes
        strings.no = FrontendStrings.uiCommonNo
        strings.showInfo = FrontendStrings.uiPanelConfigAutomationEditorShowInfo
        strings.runActions = FrontendStrings.uiPanelConfigAutomationEditorRun
        strings.runScript = FrontendStrings.uiPanelConfigScriptPickerRunScript
        strings.showTrace = FrontendStrings.uiPanelConfigAutomationEditorShowTrace
        strings.changeMode = FrontendStrings.uiPanelConfigAutomationEditorChangeMode
        strings.migrate = FrontendStrings.uiPanelConfigAutomationEditorMigrate
        strings.takeControl = FrontendStrings.uiPanelConfigAutomationEditorTakeControl
        strings.editYAML = FrontendStrings.uiPanelConfigAutomationEditorEditYaml
        strings.editUI = FrontendStrings.uiPanelConfigAutomationEditorEditUi
        strings.deleteAutomationTitle = FrontendStrings.uiPanelConfigAutomationPickerDeleteConfirmTitle
        strings.deleteScriptTitle = FrontendStrings.uiPanelConfigScriptEditorDeleteConfirmTitle
        strings.deleteText = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationPickerDeleteConfirmText,
            ["name": $0]
        ) }
        strings.migrateAutomationTitle = FrontendStrings.uiPanelConfigAutomationPickerMigrateAutomation
        strings.migrateAutomationText = FrontendStrings.uiPanelConfigAutomationPickerMigrateAutomationDescription
        strings.migrateScriptTitle = FrontendStrings.uiPanelConfigScriptPickerMigrateScript
        strings.migrateScriptText = FrontendStrings.uiPanelConfigScriptPickerMigrateScriptDescription
        strings.unsavedTitle = FrontendStrings.uiPanelConfigAutomationEditorLeaveUnsavedConfirmTitle
        strings.useWebEditor = Words.useWebEditor
        strings.unsavedAutomationText = FrontendStrings.uiPanelConfigAutomationEditorLeaveUnsavedConfirmText
        strings.unsavedScriptText = FrontendStrings.uiPanelConfigScriptEditorLeaveUnsavedConfirmText
        strings.discard = Words.discard
        strings.alias = FrontendStrings.uiPanelConfigAutomationEditorAlias
        strings.icon = FrontendStrings.uiPanelConfigAutomationEditorIcon
        strings.descriptionLabel = FrontendStrings.uiPanelConfigAutomationEditorDescriptionLabel
        strings.descriptionPlaceholder = FrontendStrings.uiPanelConfigAutomationEditorDescriptionPlaceholder
        strings.modeLabel = FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeTimeMode
        strings.modes = [
            "single": FrontendStrings.uiPanelConfigAutomationEditorModesSingle,
            "restart": FrontendStrings.uiPanelConfigAutomationEditorModesRestart,
            "queued": FrontendStrings.uiPanelConfigAutomationEditorModesQueued,
            "parallel": FrontendStrings.uiPanelConfigAutomationEditorModesParallel,
        ]
        strings.modeDescriptions = [
            "single": FrontendStrings.uiPanelConfigAutomationEditorModesSingleDescription,
            "restart": FrontendStrings.uiPanelConfigAutomationEditorModesRestartDescription,
            "queued": FrontendStrings.uiPanelConfigAutomationEditorModesQueuedDescription,
            "parallel": FrontendStrings.uiPanelConfigAutomationEditorModesParallelDescription,
        ]
        strings.maxQueued = FrontendStrings.uiPanelConfigAutomationEditorMaxQueued
        strings.maxParallel = FrontendStrings.uiPanelConfigAutomationEditorMaxParallel
        strings.triggersHeader = FrontendStrings.uiPanelConfigAutomationEditorTriggersHeader
        strings.triggersDescription = FrontendStrings.uiPanelConfigAutomationEditorTriggersDescription
        strings.conditionsHeader = FrontendStrings.uiPanelConfigAutomationEditorConditionsHeader
        strings.conditionsDescription = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationEditorConditionsDescription,
            ["user": $0]
        ) }
        strings.actionsHeader = FrontendStrings.uiPanelConfigAutomationEditorActionsHeader
        strings.actionsDescription = FrontendStrings.uiPanelConfigAutomationEditorActionsDescription
        strings.optional = FrontendStrings.uiCommonOptional
        strings.sequenceHeader = FrontendStrings.uiPanelConfigScriptEditorSequence
        strings.addTrigger = FrontendStrings.uiPanelConfigAutomationEditorTriggersAdd
        strings.addCondition = FrontendStrings.uiPanelConfigAutomationEditorConditionsAdd
        strings.addAction = FrontendStrings.uiPanelConfigAutomationEditorActionsAdd
        strings.blueprintHeader = FrontendStrings.uiPanelConfigAutomationEditorBlueprintHeader
        strings.blueprintToUse = FrontendStrings.uiPanelConfigAutomationEditorBlueprintBlueprintToUse
        strings.noBlueprints = FrontendStrings.uiPanelConfigAutomationEditorBlueprintNoBlueprints
        strings.noInputs = FrontendStrings.uiPanelConfigAutomationEditorBlueprintNoInputs
        strings.fieldsHeader = FrontendStrings.uiPanelConfigScriptEditorFieldFields
        strings.addField = FrontendStrings.uiPanelConfigScriptEditorFieldAddField
        strings.fieldKey = FrontendStrings.uiPanelConfigScriptEditorFieldKey
        strings.fieldName = FrontendStrings.uiPanelConfigAutomationEditorAlias
        strings.fieldDescription = FrontendStrings.uiPanelConfigAutomationEditorDescriptionLabel
        strings.fieldRequired = FrontendStrings.uiPanelConfigScriptEditorFieldRequired
        strings.fieldSelector = FrontendStrings.uiPanelConfigScriptEditorFieldSelector
        strings.triggerId = FrontendStrings.uiPanelConfigAutomationEditorTriggersId
        strings.continueOnError = FrontendStrings.uiPanelConfigAutomationEditorActionsContinueOnError
        strings.continueOnErrorDescription = FrontendStrings
            .uiPanelConfigAutomationEditorActionsContinueOnErrorDescription
        strings.disabled = FrontendStrings.uiPanelConfigAutomationEditorActionsDisabled
        strings.runAction = FrontendStrings.uiPanelConfigAutomationEditorActionsRun
        strings.runActionSuccess = FrontendStrings.uiPanelConfigAutomationEditorActionsRunActionSuccess
        strings.runActionError = FrontendStrings.uiPanelConfigAutomationEditorActionsRunActionError
        strings.testCondition = FrontendStrings.uiPanelConfigAutomationEditorConditionsTest
        strings.conditionPasses = FrontendStrings.uiPanelConfigAutomationEditorConditionsTestingPass
        strings.conditionFails = FrontendStrings.uiPanelConfigAutomationEditorConditionsTestingError
        strings.invalidCondition = FrontendStrings.uiPanelConfigAutomationEditorConditionsInvalidCondition
        strings.invalidAction = FrontendStrings.uiPanelConfigAutomationEditorActionsInvalidAction
        strings.unsupportedTrigger = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationEditorTriggersUnsupportedPlatform,
            ["platform": $0]
        ) }
        strings.unsupportedCondition = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationEditorConditionsUnsupportedCondition,
            ["condition": $0]
        ) }
        strings.unsupportedAction = FrontendStrings.uiPanelConfigAutomationEditorActionsUnsupportedAction
        strings.invalidYAML = Words.invalidYaml
        strings.saveFailed = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationEditorErrorsSaveFailed,
            ["problems": $0]
        ) }
        strings.problemsFound = { count in
            FrontendStrings.format(FrontendStrings.uiPanelConfigAutomationEditorErrorsProblemsFound, ["count": count])
        }
        return strings
    }
}
