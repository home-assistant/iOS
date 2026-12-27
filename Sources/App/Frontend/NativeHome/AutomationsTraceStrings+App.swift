import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Automations.Traces

extension AutomationsTraceStrings {
    /// The traces' words in the user's language, from the app's translations.
    static var app: AutomationsTraceStrings {
        var strings = AutomationsTraceStrings()
        strings.refresh = FrontendStrings.uiPanelConfigLogsRefresh
        strings.selectTrace = FrontendStrings.uiPanelConfigAutomationTraceSelectTrace
        strings.editAutomation = FrontendStrings.uiPanelConfigAutomationTraceEditAutomation
        strings.editScript = FrontendStrings.uiPanelConfigScriptTraceEditScript
        strings.olderTrace = FrontendStrings.uiPanelConfigAutomationTraceOlderTrace
        strings.newerTrace = FrontendStrings.uiPanelConfigAutomationTraceNewerTrace
        strings.noTracesFound = FrontendStrings.uiPanelConfigAutomationTraceNoTracesFound
        strings.traceNoLongerAvailable = FrontendStrings.uiPanelConfigAutomationTraceTraceNoLongerAvailable
        strings.loading = FrontendStrings.uiCommonLoading
        strings.menu = FrontendStrings.uiCommonMenu
        strings.showInfo = FrontendStrings.uiPanelConfigAutomationEditorShowInfo
        strings.loadFailed = Words.loadFailed
        strings.tabDetails = FrontendStrings.uiPanelConfigAutomationTraceTabsDetails
        strings.tabTimeline = FrontendStrings.uiPanelConfigAutomationTraceTabsTimeline
        strings.tabLogbook = FrontendStrings.uiPanelConfigAutomationTraceTabsLogbook
        strings.tabAutomationConfig = FrontendStrings.uiPanelConfigAutomationTraceTabsAutomationConfig
        strings.tabScriptConfig = FrontendStrings.uiPanelConfigAutomationTraceTabsScriptConfig
        strings.tabStepConfig = FrontendStrings.uiPanelConfigAutomationTraceTabsStepConfig
        strings.tabChangedVariables = FrontendStrings.uiPanelConfigAutomationTraceTabsChangedVariables
        strings.tabBlueprintConfig = FrontendStrings.uiPanelConfigAutomationTraceTabsBlueprintConfig
        strings.step = Words.step
        strings.pathChoose = Words.pathChoose
        strings.pathDefaultActionExecuted = FrontendStrings.uiPanelConfigAutomationTracePathDefaultActionExecuted
        strings.pathNoFurtherExecution = FrontendStrings.uiPanelConfigAutomationTracePathNoFurtherExecution
        strings.pathDisabledStep = FrontendStrings.uiPanelConfigAutomationTracePathDisabledStep
        strings.pathIteration = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationTracePathIteration,
            ["number": $0]
        ) }
        strings.pathExecuted = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationTracePathExecuted,
            ["time": $0]
        ) }
        strings.pathViewChildTrace = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationTracePathViewChildTrace,
            ["name": $0]
        ) }
        strings.pathViewChildTraceUnnamed = FrontendStrings.uiComponentsLogbookViewTrace
        strings.pathError = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationTraceMessagesError,
            ["error": $0]
        ) }
        strings.pathTemplateErrors = FrontendStrings.uiPanelConfigAutomationTracePathTemplateErrors
        strings.pathResult = FrontendStrings.uiPanelConfigAutomationTracePathResult
        strings.pathStepNotExecuted = FrontendStrings.uiPanelConfigAutomationTracePathStepNotExecuted
        strings.pathNotTriggered = FrontendStrings.uiPanelConfigAutomationTracePathNotTriggered
        strings.pathNoLogbookEntries = FrontendStrings.uiPanelConfigAutomationTracePathNoLogbookEntries
        strings.pathNoVariablesChanged = FrontendStrings.uiPanelConfigAutomationTracePathNoVariablesChanged
        strings.pathUnableToFindConfig = FrontendStrings.uiPanelConfigAutomationTracePathUnableToFindConfig
        strings.pathEntity = { FrontendStrings.format(
            FrontendStrings.uiComponentsRelatedFilterMenuFilteredByEntity,
            ["entity_name": $0]
        ) }
        strings.chooseOption = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationEditorActionsTypeChooseOption,
            ["number": $0]
        ) }
        strings.noActionExecuted = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationTraceMessagesNoActionExecuted,
            ["name": $0]
        ) }
        strings.defaultActionExecuted = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationTraceMessagesDefaultActionExecuted,
            ["name": $0]
        ) }
        strings.actionExecuted = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationTraceMessagesActionExecuted,
            ["action": $0]
        ) }
        strings.optionExecuted = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationTraceMessagesOptionExecuted,
            ["option": $0]
        ) }
        strings.messageError = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationTraceMessagesError,
            ["error": $0]
        ) }
        strings.executeInParallel = FrontendStrings.uiPanelConfigAutomationTraceMessagesExecuteInParallel
        strings.messageIf = FrontendStrings.uiPanelConfigAutomationTraceMessagesIf
        strings.messageChoose = FrontendStrings.uiPanelConfigAutomationTraceMessagesChoose
        strings.stillRunning = FrontendStrings.uiPanelConfigAutomationTraceMessagesStillRunning
        strings.debugged = FrontendStrings.uiPanelConfigAutomationTraceMessagesDebugged
        strings.finished = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationTraceMessagesFinished,
            ["time": $0, "executiontime": $1]
        ) }
        strings.aborted = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationTraceMessagesAborted,
            ["time": $0, "executiontime": $1]
        ) }
        strings.cancelled = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationTraceMessagesCancelled,
            ["time": $0, "executiontime": $1]
        ) }
        strings.stoppedFailedConditions = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationTraceMessagesStoppedFailedConditions,
            ["time": $0, "executiontime": $1]
        ) }
        strings.stoppedFailedSingle = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationTraceMessagesStoppedFailedSingle,
            ["time": $0, "executiontime": $1]
        ) }
        strings.stoppedFailedMaxRuns = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationTraceMessagesStoppedFailedMaxRuns,
            ["time": $0, "executiontime": $1]
        ) }
        strings.stoppedError = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationTraceMessagesStoppedError,
            ["time": $0, "executiontime": $1]
        ) }
        strings.stoppedUnknownReason = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationTraceMessagesStoppedUnknownReason,
            ["reason": $0, "time": $1, "executiontime": $2]
        ) }
        strings.evaluatedNotTriggered = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationTraceMessagesEvaluatedNotTriggered,
            ["time": $0]
        ) }
        strings.notTriggered = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationTraceMessagesNotTriggered,
            ["time": $0]
        ) }
        strings.disabled = FrontendStrings.uiPanelConfigAutomationTraceMessagesDisabled
        strings.showMoreItems = { count in
            FrontendStrings.format(FrontendStrings.uiPanelConfigAutomationTraceMessagesShowMoreItems, ["count": count])
        }
        strings.triggeredBy = { alias, trigger, time in
            switch (alias, trigger) {
            case let (alias?, trigger?): Words.TriggeredBy.aliasTrigger(alias, trigger, time)
            case let (alias?, nil): Words.TriggeredBy.aliasManually(alias, time)
            case let (nil, trigger?): Words.TriggeredBy.trigger(trigger, time)
            case (nil, nil): Words.TriggeredBy.manually(time)
            }
        }
        strings.pathErrorMessage = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationTraceMessagesPathError,
            ["path": $0]
        ) }
        strings.notAllEntriesRelatedAutomation = FrontendStrings
            .uiPanelConfigAutomationTraceMessagesNotAllEntriesAreRelatedAutomationNote
        strings.notAllEntriesRelatedScript = FrontendStrings
            .uiPanelConfigAutomationTraceMessagesNotAllEntriesAreRelatedScriptNote
        strings.later = { Words.later($0) }
        strings.turned = { Words.turned($0) }
        strings.waitOnComplete = FrontendStrings.uiPanelConfigAutomationEditorActionsTypeWaitForTriggerOnComplete
        strings.waitOnTimeout = FrontendStrings.uiPanelConfigAutomationEditorActionsTypeWaitForTriggerOnTimeout
        strings.pickerStillRunning = FrontendStrings.uiPanelConfigAutomationTraceMessagesStillRunning
        strings.pickerDebugged = FrontendStrings.uiPanelConfigAutomationTraceMessagesDebugged
        strings.pickerFinished = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationTracePickerFinished,
            ["executiontime": $0]
        ) }
        strings.pickerAborted = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationTracePickerAborted,
            ["executiontime": $0]
        ) }
        strings.pickerCancelled = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationTracePickerCancelled,
            ["executiontime": $0]
        ) }
        strings.pickerStoppedFailedConditions = FrontendStrings
            .uiPanelConfigAutomationTracePickerStoppedFailedConditions
        strings.pickerStoppedFailedSingle = FrontendStrings.uiPanelConfigAutomationTracePickerStoppedFailedSingle
        strings.pickerStoppedFailedMaxRuns = FrontendStrings.uiPanelConfigAutomationTracePickerStoppedFailedMaxRuns
        strings.pickerStoppedError = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationTracePickerStoppedError,
            ["error": $0, "executiontime": $1]
        ) }
        strings.pickerStoppedUnknownReason = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationTracePickerStoppedUnknownReason,
            ["executiontime": $0]
        ) }
        strings.pickerNotTriggered = FrontendStrings.uiPanelConfigAutomationTracePickerNotTriggered
        return strings
    }
}
