import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Automations.Traces

extension AutomationsTraceStrings {
    /// The traces' words in the user's language, from the app's translations.
    static var app: AutomationsTraceStrings {
        var strings = AutomationsTraceStrings()
        strings.refresh = Words.refresh
        strings.selectTrace = Words.selectTrace
        strings.editAutomation = Words.editAutomation
        strings.editScript = Words.editScript
        strings.olderTrace = Words.olderTrace
        strings.newerTrace = Words.newerTrace
        strings.noTracesFound = Words.noTracesFound
        strings.traceNoLongerAvailable = Words.traceNoLongerAvailable
        strings.loading = Words.loading
        strings.menu = Words.menu
        strings.showInfo = Words.showInfo
        strings.loadFailed = Words.loadFailed
        strings.tabDetails = Words.tabDetails
        strings.tabTimeline = Words.tabTimeline
        strings.tabLogbook = Words.tabLogbook
        strings.tabAutomationConfig = Words.tabAutomationConfig
        strings.tabScriptConfig = Words.tabScriptConfig
        strings.tabStepConfig = Words.tabStepConfig
        strings.tabChangedVariables = Words.tabChangedVariables
        strings.tabBlueprintConfig = Words.tabBlueprintConfig
        strings.step = Words.step
        strings.pathChoose = Words.pathChoose
        strings.pathDefaultActionExecuted = Words.pathDefaultActionExecuted
        strings.pathNoFurtherExecution = Words.pathNoFurtherExecution
        strings.pathDisabledStep = Words.pathDisabledStep
        strings.pathIteration = { Words.pathIteration($0) }
        strings.pathExecuted = { Words.pathExecuted($0) }
        strings.pathViewChildTrace = { Words.pathViewChildTrace($0) }
        strings.pathViewChildTraceUnnamed = Words.pathViewChildTraceUnnamed
        strings.pathError = { Words.pathError($0) }
        strings.pathTemplateErrors = Words.pathTemplateErrors
        strings.pathResult = Words.pathResult
        strings.pathStepNotExecuted = Words.pathStepNotExecuted
        strings.pathNotTriggered = Words.pathNotTriggered
        strings.pathNoLogbookEntries = Words.pathNoLogbookEntries
        strings.pathNoVariablesChanged = Words.pathNoVariablesChanged
        strings.pathUnableToFindConfig = Words.pathUnableToFindConfig
        strings.pathEntity = { Words.pathEntity($0) }
        strings.chooseOption = { Words.chooseOption($0) }
        strings.noActionExecuted = { Words.noActionExecuted($0) }
        strings.defaultActionExecuted = { Words.defaultActionExecuted($0) }
        strings.actionExecuted = { Words.actionExecuted($0) }
        strings.optionExecuted = { Words.optionExecuted($0) }
        strings.messageError = { Words.messageError($0) }
        strings.executeInParallel = Words.executeInParallel
        strings.messageIf = Words.messageIf
        strings.messageChoose = Words.messageChoose
        strings.stillRunning = Words.stillRunning
        strings.debugged = Words.debugged
        strings.finished = { Words.finished($0, $1) }
        strings.aborted = { Words.aborted($0, $1) }
        strings.cancelled = { Words.cancelled($0, $1) }
        strings.stoppedFailedConditions = { Words.stoppedFailedConditions($0, $1) }
        strings.stoppedFailedSingle = { Words.stoppedFailedSingle($0, $1) }
        strings.stoppedFailedMaxRuns = { Words.stoppedFailedMaxRuns($0, $1) }
        strings.stoppedError = { Words.stoppedError($0, $1) }
        strings.stoppedUnknownReason = { Words.stoppedUnknownReason($0, $1, $2) }
        strings.evaluatedNotTriggered = { Words.evaluatedNotTriggered($0) }
        strings.notTriggered = { Words.notTriggered($0) }
        strings.disabled = Words.disabled
        strings.showMoreItems = { count in
            count == 1 ? Words.ShowMoreItems.one(count) : Words.ShowMoreItems.other(count)
        }
        strings.triggeredBy = { alias, trigger, time in
            switch (alias, trigger) {
            case let (alias?, trigger?): Words.TriggeredBy.aliasTrigger(alias, trigger, time)
            case let (alias?, nil): Words.TriggeredBy.aliasManually(alias, time)
            case let (nil, trigger?): Words.TriggeredBy.trigger(trigger, time)
            case (nil, nil): Words.TriggeredBy.manually(time)
            }
        }
        strings.pathErrorMessage = { Words.pathErrorMessage($0) }
        strings.notAllEntriesRelatedAutomation = Words.notAllEntriesRelatedAutomation
        strings.notAllEntriesRelatedScript = Words.notAllEntriesRelatedScript
        strings.later = { Words.later($0) }
        strings.turned = { Words.turned($0) }
        strings.waitOnComplete = Words.waitOnComplete
        strings.waitOnTimeout = Words.waitOnTimeout
        strings.pickerStillRunning = Words.pickerStillRunning
        strings.pickerDebugged = Words.pickerDebugged
        strings.pickerFinished = { Words.pickerFinished($0) }
        strings.pickerAborted = { Words.pickerAborted($0) }
        strings.pickerCancelled = { Words.pickerCancelled($0) }
        strings.pickerStoppedFailedConditions = Words.pickerStoppedFailedConditions
        strings.pickerStoppedFailedSingle = Words.pickerStoppedFailedSingle
        strings.pickerStoppedFailedMaxRuns = Words.pickerStoppedFailedMaxRuns
        strings.pickerStoppedError = { Words.pickerStoppedError($0, $1) }
        strings.pickerStoppedUnknownReason = { Words.pickerStoppedUnknownReason($0) }
        strings.pickerNotTriggered = Words.pickerNotTriggered
        return strings
    }
}
