import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The words the automation, script and scene editors, the traces and the blueprints say in the app's
/// language: in English each is the kit's own, whatever it names or counts, so nothing the pages say
/// changes with the translation's wiring.
///
/// Generated with the translation (`automations-gen/gen.py`) from the kit's declarations.
struct AutomationsStringsAppTests {
    private let app = AutomationsStrings.app
    private let kit = AutomationsStrings()

    private func same(_ app: String, _ kit: String, _ name: String, line: Int = #line) {
        #expect(app == kit, "\(name)", sourceLocation: SourceLocation(
            fileID: #fileID, filePath: #filePath, line: line, column: 1
        ))
    }

    private func same(_ app: [String: String], _ kit: [String: String], _ name: String) {
        #expect(app == kit, "\(name)")
        #expect(!app.isEmpty, "\(name)")
    }

    @Test func theEditorWordsAreTheKitsInEnglish1() {
        let app = app.editor
        let kit = kit.editor
        same(app.save, kit.save, "save")
        same(app.cancel, kit.cancel, "cancel")
        same(app.delete, kit.delete, "delete")
        same(app.duplicate, kit.duplicate, "duplicate")
        same(app.rename, kit.rename, "rename")
        same(app.add, kit.add, "add")
        same(app.enable, kit.enable, "enable")
        same(app.disable, kit.disable, "disable")
        same(app.ok, kit.ok, "ok")
        same(app.edit, kit.edit, "edit")
        same(app.createAutomation, kit.createAutomation, "createAutomation")
        same(app.createScript, kit.createScript, "createScript")
        same(app.createScene, kit.createScene, "createScene")
        same(app.moveUp, kit.moveUp, "moveUp")
        same(app.moveDown, kit.moveDown, "moveDown")
        same(app.leave, kit.leave, "leave")
        same(app.stay, kit.stay, "stay")
        same(app.failed, kit.failed, "failed")
        same(app.newAutomation, kit.newAutomation, "newAutomation")
        same(app.newScript, kit.newScript, "newScript")
        same(app.missingName, kit.missingName, "missingName")
        same(app.automationReadOnly, kit.automationReadOnly, "automationReadOnly")
        same(app.scriptReadOnly, kit.scriptReadOnly, "scriptReadOnly")
        same(app.automationUnavailable, kit.automationUnavailable, "automationUnavailable")
        same(app.scriptUnavailable, kit.scriptUnavailable, "scriptUnavailable")
        same(app.automationDisabled, kit.automationDisabled, "automationDisabled")
        same(app.automationNotEditable, kit.automationNotEditable, "automationNotEditable")
        same(app.scriptNotEditable, kit.scriptNotEditable, "scriptNotEditable")
        same(app.deprecatedTitle, kit.deprecatedTitle, "deprecatedTitle")
        same(app.deprecatedDescription, kit.deprecatedDescription, "deprecatedDescription")
        same(app.automationConfirmTakeControl, kit.automationConfirmTakeControl, "automationConfirmTakeControl")
        same(app.scriptConfirmTakeControl, kit.scriptConfirmTakeControl, "scriptConfirmTakeControl")
        same(app.yes, kit.yes, "yes")
        same(app.no, kit.no, "no")
        same(app.showInfo, kit.showInfo, "showInfo")
        same(app.runActions, kit.runActions, "runActions")
        same(app.runScript, kit.runScript, "runScript")
        same(app.showTrace, kit.showTrace, "showTrace")
        same(app.changeMode, kit.changeMode, "changeMode")
        same(app.migrate, kit.migrate, "migrate")
        same(app.takeControl, kit.takeControl, "takeControl")
        same(app.editYAML, kit.editYAML, "editYAML")
        same(app.editUI, kit.editUI, "editUI")
        same(app.deleteAutomationTitle, kit.deleteAutomationTitle, "deleteAutomationTitle")
        same(app.deleteScriptTitle, kit.deleteScriptTitle, "deleteScriptTitle")
    }

    @Test func theEditorWordsAreTheKitsInEnglish2() {
        let app = app.editor
        let kit = kit.editor
        same(app.deleteText("Alpha"), kit.deleteText("Alpha"), "deleteText")
        same(app.migrateAutomationTitle, kit.migrateAutomationTitle, "migrateAutomationTitle")
        same(app.migrateAutomationText, kit.migrateAutomationText, "migrateAutomationText")
        same(app.migrateScriptTitle, kit.migrateScriptTitle, "migrateScriptTitle")
        same(app.migrateScriptText, kit.migrateScriptText, "migrateScriptText")
        same(app.unsavedTitle, kit.unsavedTitle, "unsavedTitle")
        same(app.unsavedAutomationText, kit.unsavedAutomationText, "unsavedAutomationText")
        same(app.unsavedScriptText, kit.unsavedScriptText, "unsavedScriptText")
        same(app.discard, kit.discard, "discard")
        same(app.useWebEditor, kit.useWebEditor, "useWebEditor")
        same(app.alias, kit.alias, "alias")
        same(app.icon, kit.icon, "icon")
        same(app.descriptionLabel, kit.descriptionLabel, "descriptionLabel")
        same(app.descriptionPlaceholder, kit.descriptionPlaceholder, "descriptionPlaceholder")
        same(app.modeLabel, kit.modeLabel, "modeLabel")
        same(app.modes, kit.modes, "modes")
        same(app.modeDescriptions, kit.modeDescriptions, "modeDescriptions")
        same(app.maxQueued, kit.maxQueued, "maxQueued")
        same(app.maxParallel, kit.maxParallel, "maxParallel")
        same(app.triggersHeader, kit.triggersHeader, "triggersHeader")
        same(app.triggersDescription, kit.triggersDescription, "triggersDescription")
        same(app.conditionsHeader, kit.conditionsHeader, "conditionsHeader")
        same(app.conditionsDescription("Alpha"), kit.conditionsDescription("Alpha"), "conditionsDescription")
        same(app.actionsHeader, kit.actionsHeader, "actionsHeader")
        same(app.actionsDescription, kit.actionsDescription, "actionsDescription")
        same(app.optional, kit.optional, "optional")
        same(app.sequenceHeader, kit.sequenceHeader, "sequenceHeader")
        same(app.addTrigger, kit.addTrigger, "addTrigger")
        same(app.addCondition, kit.addCondition, "addCondition")
        same(app.addAction, kit.addAction, "addAction")
        same(app.blueprintHeader, kit.blueprintHeader, "blueprintHeader")
        same(app.blueprintToUse, kit.blueprintToUse, "blueprintToUse")
        same(app.noBlueprints, kit.noBlueprints, "noBlueprints")
        same(app.noInputs, kit.noInputs, "noInputs")
        same(app.fieldsHeader, kit.fieldsHeader, "fieldsHeader")
        same(app.addField, kit.addField, "addField")
        same(app.fieldKey, kit.fieldKey, "fieldKey")
        same(app.fieldName, kit.fieldName, "fieldName")
        same(app.fieldDescription, kit.fieldDescription, "fieldDescription")
        same(app.fieldRequired, kit.fieldRequired, "fieldRequired")
        same(app.fieldSelector, kit.fieldSelector, "fieldSelector")
        same(app.triggerId, kit.triggerId, "triggerId")
        same(app.continueOnError, kit.continueOnError, "continueOnError")
        same(app.continueOnErrorDescription, kit.continueOnErrorDescription, "continueOnErrorDescription")
        same(app.disabled, kit.disabled, "disabled")
        same(app.runAction, kit.runAction, "runAction")
        same(app.runActionSuccess, kit.runActionSuccess, "runActionSuccess")
        same(app.runActionError, kit.runActionError, "runActionError")
        same(app.testCondition, kit.testCondition, "testCondition")
        same(app.conditionPasses, kit.conditionPasses, "conditionPasses")
    }

    @Test func theEditorWordsAreTheKitsInEnglish3() {
        let app = app.editor
        let kit = kit.editor
        same(app.conditionFails, kit.conditionFails, "conditionFails")
        same(app.invalidCondition, kit.invalidCondition, "invalidCondition")
        same(app.invalidAction, kit.invalidAction, "invalidAction")
        same(app.unsupportedTrigger("Alpha"), kit.unsupportedTrigger("Alpha"), "unsupportedTrigger")
        same(app.unsupportedCondition("Alpha"), kit.unsupportedCondition("Alpha"), "unsupportedCondition")
        same(app.unsupportedAction, kit.unsupportedAction, "unsupportedAction")
        same(app.invalidYAML, kit.invalidYAML, "invalidYAML")
        same(app.saveFailed("Alpha"), kit.saveFailed("Alpha"), "saveFailed")
        same(app.problemsFound(0), kit.problemsFound(0), "problemsFound")
        same(app.problemsFound(1), kit.problemsFound(1), "problemsFound")
        same(app.problemsFound(2), kit.problemsFound(2), "problemsFound")
        same(app.problemsFound(7), kit.problemsFound(7), "problemsFound")
    }

    @Test func theElementsWordsAreTheKitsInEnglish1() {
        let app = app.elements
        let kit = kit.elements
        same(app.triggerTypes, kit.triggerTypes, "triggerTypes")
        same(app.conditionTypes, kit.conditionTypes, "conditionTypes")
        same(app.actionTypes, kit.actionTypes, "actionTypes")
        same(app.fieldLabels, kit.fieldLabels, "fieldLabels")
        same(app.optionLabels, kit.optionLabels, "optionLabels")
        same(app.timePatternHelp, kit.timePatternHelp, "timePatternHelp")
        same(app.webhookIdHelp, kit.webhookIdHelp, "webhookIdHelp")
        same(app.responseVariableHelp, kit.responseVariableHelp, "responseVariableHelp")
        same(app.fromIntegrations, kit.fromIntegrations, "fromIntegrations")
        same(app.platformTarget, kit.platformTarget, "platformTarget")
        same(app.chooseOption(0), kit.chooseOption(0), "chooseOption")
        same(app.chooseOption(1), kit.chooseOption(1), "chooseOption")
        same(app.chooseOption(2), kit.chooseOption(2), "chooseOption")
        same(app.chooseOption(7), kit.chooseOption(7), "chooseOption")
        same(app.addOption, kit.addOption, "addOption")
        same(app.removeOption, kit.removeOption, "removeOption")
        same(app.chooseConditions, kit.chooseConditions, "chooseConditions")
        same(app.chooseSequence, kit.chooseSequence, "chooseSequence")
        same(app.chooseDefault, kit.chooseDefault, "chooseDefault")
        same(app.ifHeader, kit.ifHeader, "ifHeader")
        same(app.thenHeader, kit.thenHeader, "thenHeader")
        same(app.elseHeader, kit.elseHeader, "elseHeader")
        same(app.repeatSequence, kit.repeatSequence, "repeatSequence")
        same(app.repeatConditions, kit.repeatConditions, "repeatConditions")
        same(app.triggers, kit.triggers, "triggers")
        same(app.conditions, kit.conditions, "conditions")
        same(app.actions, kit.actions, "actions")
        same(app.onComplete, kit.onComplete, "onComplete")
        same(app.onTimeout, kit.onTimeout, "onTimeout")
        same(app.deviceTrigger, kit.deviceTrigger, "deviceTrigger")
        same(app.deviceCondition, kit.deviceCondition, "deviceCondition")
        same(app.deviceAction, kit.deviceAction, "deviceAction")
        same(app.deviceOffersNone, kit.deviceOffersNone, "deviceOffersNone")
        same(app.deviceRequired, kit.deviceRequired, "deviceRequired")
        same(
            app.stateChanged("Alpha", "Beta", "Gamma", "Delta"),
            kit.stateChanged("Alpha", "Beta", "Gamma", "Delta"),
            "stateChanged"
        )
        same(
            app.stateChanged("Alpha", "Beta", "Gamma", nil),
            kit.stateChanged("Alpha", "Beta", "Gamma", nil),
            "stateChanged"
        )
        same(
            app.stateChanged("Alpha", "Beta", nil, "Delta"),
            kit.stateChanged("Alpha", "Beta", nil, "Delta"),
            "stateChanged"
        )
        same(app.stateChanged("Alpha", "Beta", nil, nil), kit.stateChanged("Alpha", "Beta", nil, nil), "stateChanged")
        same(
            app.stateChanged("Alpha", nil, "Gamma", "Delta"),
            kit.stateChanged("Alpha", nil, "Gamma", "Delta"),
            "stateChanged"
        )
        same(app.stateChanged("Alpha", nil, "Gamma", nil), kit.stateChanged("Alpha", nil, "Gamma", nil), "stateChanged")
        same(app.stateChanged("Alpha", nil, nil, "Delta"), kit.stateChanged("Alpha", nil, nil, "Delta"), "stateChanged")
        same(app.stateChanged("Alpha", nil, nil, nil), kit.stateChanged("Alpha", nil, nil, nil), "stateChanged")
        same(
            app.numericStateCrossed("Alpha", "Beta", "Gamma"),
            kit.numericStateCrossed("Alpha", "Beta", "Gamma"),
            "numericStateCrossed"
        )
        same(
            app.numericStateCrossed("Alpha", "Beta", nil),
            kit.numericStateCrossed("Alpha", "Beta", nil),
            "numericStateCrossed"
        )
        same(
            app.numericStateCrossed("Alpha", nil, "Gamma"),
            kit.numericStateCrossed("Alpha", nil, "Gamma"),
            "numericStateCrossed"
        )
        same(
            app.numericStateCrossed("Alpha", nil, nil),
            kit.numericStateCrossed("Alpha", nil, nil),
            "numericStateCrossed"
        )
        same(app.timeIs("Alpha", "Beta"), kit.timeIs("Alpha", "Beta"), "timeIs")
        same(app.timeIs("Alpha", nil), kit.timeIs("Alpha", nil), "timeIs")
        same(app.timePattern, kit.timePattern, "timePattern")
        same(app.sunRises("Alpha"), kit.sunRises("Alpha"), "sunRises")
        same(app.sunRises(nil), kit.sunRises(nil), "sunRises")
        same(app.sunSets("Alpha"), kit.sunSets("Alpha"), "sunSets")
        same(app.sunSets(nil), kit.sunSets(nil), "sunSets")
        same(app.zoneEntered("Alpha", "Beta"), kit.zoneEntered("Alpha", "Beta"), "zoneEntered")
        same(app.zoneLeft("Alpha", "Beta"), kit.zoneLeft("Alpha", "Beta"), "zoneLeft")
        same(app.eventFired("Alpha"), kit.eventFired("Alpha"), "eventFired")
        same(app.templateTrue, kit.templateTrue, "templateTrue")
        same(app.homeAssistantStarted, kit.homeAssistantStarted, "homeAssistantStarted")
        same(app.homeAssistantShutDown, kit.homeAssistantShutDown, "homeAssistantShutDown")
        same(app.webhookReceived, kit.webhookReceived, "webhookReceived")
        same(app.mqttReceived, kit.mqttReceived, "mqttReceived")
    }

    @Test func theElementsWordsAreTheKitsInEnglish2() {
        let app = app.elements
        let kit = kit.elements
        same(app.tagScanned, kit.tagScanned, "tagScanned")
        same(app.calendarEvent(true), kit.calendarEvent(true), "calendarEvent")
        same(app.calendarEvent(false), kit.calendarEvent(false), "calendarEvent")
        same(app.sentenceSaid("Alpha"), kit.sentenceSaid("Alpha"), "sentenceSaid")
        same(app.sentenceSaid(nil), kit.sentenceSaid(nil), "sentenceSaid")
        same(app.notificationUpdated, kit.notificationUpdated, "notificationUpdated")
        same(app.geoLocation("Alpha", true, "Gamma"), kit.geoLocation("Alpha", true, "Gamma"), "geoLocation")
        same(app.geoLocation("Alpha", false, "Gamma"), kit.geoLocation("Alpha", false, "Gamma"), "geoLocation")
        same(app.anyTrigger(0), kit.anyTrigger(0), "anyTrigger")
        same(app.anyTrigger(1), kit.anyTrigger(1), "anyTrigger")
        same(app.anyTrigger(2), kit.anyTrigger(2), "anyTrigger")
        same(app.anyTrigger(7), kit.anyTrigger(7), "anyTrigger")
        same(app.deviceElement("Alpha", "Beta"), kit.deviceElement("Alpha", "Beta"), "deviceElement")
        same(app.stateIs("Alpha", "Beta", "Gamma"), kit.stateIs("Alpha", "Beta", "Gamma"), "stateIs")
        same(app.stateIs("Alpha", "Beta", nil), kit.stateIs("Alpha", "Beta", nil), "stateIs")
        same(
            app.numericStateIs("Alpha", "Beta", "Gamma"),
            kit.numericStateIs("Alpha", "Beta", "Gamma"),
            "numericStateIs"
        )
        same(app.numericStateIs("Alpha", "Beta", nil), kit.numericStateIs("Alpha", "Beta", nil), "numericStateIs")
        same(app.numericStateIs("Alpha", nil, "Gamma"), kit.numericStateIs("Alpha", nil, "Gamma"), "numericStateIs")
        same(app.numericStateIs("Alpha", nil, nil), kit.numericStateIs("Alpha", nil, nil), "numericStateIs")
        same(app.timeBetween("Alpha", "Beta", "Gamma"), kit.timeBetween("Alpha", "Beta", "Gamma"), "timeBetween")
        same(app.timeBetween("Alpha", "Beta", nil), kit.timeBetween("Alpha", "Beta", nil), "timeBetween")
        same(app.timeBetween("Alpha", nil, "Gamma"), kit.timeBetween("Alpha", nil, "Gamma"), "timeBetween")
        same(app.timeBetween("Alpha", nil, nil), kit.timeBetween("Alpha", nil, nil), "timeBetween")
        same(app.timeBetween(nil, "Beta", "Gamma"), kit.timeBetween(nil, "Beta", "Gamma"), "timeBetween")
        same(app.timeBetween(nil, "Beta", nil), kit.timeBetween(nil, "Beta", nil), "timeBetween")
        same(app.timeBetween(nil, nil, "Gamma"), kit.timeBetween(nil, nil, "Gamma"), "timeBetween")
        same(app.timeBetween(nil, nil, nil), kit.timeBetween(nil, nil, nil), "timeBetween")
        same(app.timeOffset("Alpha", "Beta"), kit.timeOffset("Alpha", "Beta"), "timeOffset")
        same(app.timeOutside("Alpha", "Beta", "Gamma"), kit.timeOutside("Alpha", "Beta", "Gamma"), "timeOutside")
        same(app.timeOutside("Alpha", "Beta", nil), kit.timeOutside("Alpha", "Beta", nil), "timeOutside")
        same(app.sunBetween("Alpha", "Beta"), kit.sunBetween("Alpha", "Beta"), "sunBetween")
        same(app.sunBetween("Alpha", nil), kit.sunBetween("Alpha", nil), "sunBetween")
        same(app.sunBetween(nil, "Beta"), kit.sunBetween(nil, "Beta"), "sunBetween")
        same(app.sunBetween(nil, nil), kit.sunBetween(nil, nil), "sunBetween")
        same(app.inZone("Alpha", "Beta"), kit.inZone("Alpha", "Beta"), "inZone")
        same(app.templateRendersTrue, kit.templateRendersTrue, "templateRendersTrue")
        same(app.triggeredBy("Alpha"), kit.triggeredBy("Alpha"), "triggeredBy")
        same(app.allMatch(0), kit.allMatch(0), "allMatch")
        same(app.allMatch(1), kit.allMatch(1), "allMatch")
        same(app.allMatch(2), kit.allMatch(2), "allMatch")
        same(app.allMatch(7), kit.allMatch(7), "allMatch")
        same(app.anyMatch(0), kit.anyMatch(0), "anyMatch")
        same(app.anyMatch(1), kit.anyMatch(1), "anyMatch")
        same(app.anyMatch(2), kit.anyMatch(2), "anyMatch")
        same(app.anyMatch(7), kit.anyMatch(7), "anyMatch")
        same(app.noneMatch(0), kit.noneMatch(0), "noneMatch")
        same(app.noneMatch(1), kit.noneMatch(1), "noneMatch")
        same(app.noneMatch(2), kit.noneMatch(2), "noneMatch")
        same(app.noneMatch(7), kit.noneMatch(7), "noneMatch")
        same(app.performAction, kit.performAction, "performAction")
        same(app.performNamed("Alpha", "Beta"), kit.performNamed("Alpha", "Beta"), "performNamed")
        same(app.performNamed("Alpha", nil), kit.performNamed("Alpha", nil), "performNamed")
        same(app.delayFor("Alpha"), kit.delayFor("Alpha"), "delayFor")
        same(app.waitForTemplate, kit.waitForTemplate, "waitForTemplate")
        same(app.waitForTriggers(0), kit.waitForTriggers(0), "waitForTriggers")
        same(app.waitForTriggers(1), kit.waitForTriggers(1), "waitForTriggers")
        same(app.waitForTriggers(2), kit.waitForTriggers(2), "waitForTriggers")
        same(app.waitForTriggers(7), kit.waitForTriggers(7), "waitForTriggers")
        same(app.fireEvent("Alpha"), kit.fireEvent("Alpha"), "fireEvent")
        same(app.repeatCount("Alpha"), kit.repeatCount("Alpha"), "repeatCount")
        same(app.repeatWhile, kit.repeatWhile, "repeatWhile")
        same(app.repeatUntil, kit.repeatUntil, "repeatUntil")
        same(app.repeatForEach, kit.repeatForEach, "repeatForEach")
        same(app.chooseBetween(0), kit.chooseBetween(0), "chooseBetween")
        same(app.chooseBetween(1), kit.chooseBetween(1), "chooseBetween")
        same(app.chooseBetween(2), kit.chooseBetween(2), "chooseBetween")
        same(app.chooseBetween(7), kit.chooseBetween(7), "chooseBetween")
        same(app.ifThen, kit.ifThen, "ifThen")
        same(app.ifThenElse, kit.ifThenElse, "ifThenElse")
        same(app.stop("Alpha"), kit.stop("Alpha"), "stop")
        same(app.stop(nil), kit.stop(nil), "stop")
        same(app.runInSequence(0), kit.runInSequence(0), "runInSequence")
        same(app.runInSequence(1), kit.runInSequence(1), "runInSequence")
        same(app.runInSequence(2), kit.runInSequence(2), "runInSequence")
        same(app.runInSequence(7), kit.runInSequence(7), "runInSequence")
        same(app.runInParallel(0), kit.runInParallel(0), "runInParallel")
        same(app.runInParallel(1), kit.runInParallel(1), "runInParallel")
        same(app.runInParallel(2), kit.runInParallel(2), "runInParallel")
        same(app.runInParallel(7), kit.runInParallel(7), "runInParallel")
        same(app.defineVariables("Alpha"), kit.defineVariables("Alpha"), "defineVariables")
        same(app.test("Alpha"), kit.test("Alpha"), "test")
        same(app.setResponse("Alpha"), kit.setResponse("Alpha"), "setResponse")
        same(app.everyEntity, kit.everyEntity, "everyEntity")
    }

    @Test func theScenesWordsAreTheKitsInEnglish1() {
        let app = app.scenes
        let kit = kit.scenes
        same(app.newScene, kit.newScene, "newScene")
        same(app.name, kit.name, "name")
        same(app.icon, kit.icon, "icon")
        same(app.missingName, kit.missingName, "missingName")
        same(app.notEditable, kit.notEditable, "notEditable")
        same(app.reviewMode, kit.reviewMode, "reviewMode")
        same(app.reviewModeDetail, kit.reviewModeDetail, "reviewModeDetail")
        same(app.liveEdit, kit.liveEdit, "liveEdit")
        same(app.liveEditDetail, kit.liveEditDetail, "liveEditDetail")
        same(app.enterLiveUnsaved, kit.enterLiveUnsaved, "enterLiveUnsaved")
        same(app.saveBeforeLive, kit.saveBeforeLive, "saveBeforeLive")
        same(app.switchToReview, kit.switchToReview, "switchToReview")
        same(app.unsavedTitle, kit.unsavedTitle, "unsavedTitle")
        same(app.unsavedText, kit.unsavedText, "unsavedText")
        same(app.apply, kit.apply, "apply")
        same(app.deleteScene, kit.deleteScene, "deleteScene")
        same(app.duplicateScene, kit.duplicateScene, "duplicateScene")
        same(app.duplicateSuffix, kit.duplicateSuffix, "duplicateSuffix")
        same(app.deleteTitle, kit.deleteTitle, "deleteTitle")
        same(app.devicesHeader, kit.devicesHeader, "devicesHeader")
        same(app.devicesIntroduction, kit.devicesIntroduction, "devicesIntroduction")
        same(app.devicesIntroductionReview, kit.devicesIntroductionReview, "devicesIntroductionReview")
        same(app.addDevice, kit.addDevice, "addDevice")
        same(app.entitiesHeader, kit.entitiesHeader, "entitiesHeader")
        same(app.entitiesIntroduction, kit.entitiesIntroduction, "entitiesIntroduction")
        same(app.entitiesIntroductionReview, kit.entitiesIntroductionReview, "entitiesIntroductionReview")
        same(app.removeDevice, kit.removeDevice, "removeDevice")
        same(app.removeEntity, kit.removeEntity, "removeEntity")
        same(app.addEntity, kit.addEntity, "addEntity")
        same(app.entitiesWithoutDevice, kit.entitiesWithoutDevice, "entitiesWithoutDevice")
    }

    @Test func theTracesWordsAreTheKitsInEnglish1() {
        let app = app.traces
        let kit = kit.traces
        same(app.refresh, kit.refresh, "refresh")
        same(app.selectTrace, kit.selectTrace, "selectTrace")
        same(app.editAutomation, kit.editAutomation, "editAutomation")
        same(app.editScript, kit.editScript, "editScript")
        same(app.olderTrace, kit.olderTrace, "olderTrace")
        same(app.newerTrace, kit.newerTrace, "newerTrace")
        same(app.noTracesFound, kit.noTracesFound, "noTracesFound")
        same(app.traceNoLongerAvailable, kit.traceNoLongerAvailable, "traceNoLongerAvailable")
        same(app.loading, kit.loading, "loading")
        same(app.menu, kit.menu, "menu")
        same(app.showInfo, kit.showInfo, "showInfo")
        same(app.loadFailed, kit.loadFailed, "loadFailed")
        same(app.tabDetails, kit.tabDetails, "tabDetails")
        same(app.tabTimeline, kit.tabTimeline, "tabTimeline")
        same(app.tabLogbook, kit.tabLogbook, "tabLogbook")
        same(app.tabAutomationConfig, kit.tabAutomationConfig, "tabAutomationConfig")
        same(app.tabScriptConfig, kit.tabScriptConfig, "tabScriptConfig")
        same(app.tabStepConfig, kit.tabStepConfig, "tabStepConfig")
        same(app.tabChangedVariables, kit.tabChangedVariables, "tabChangedVariables")
        same(app.tabBlueprintConfig, kit.tabBlueprintConfig, "tabBlueprintConfig")
        same(app.step, kit.step, "step")
        same(app.pathChoose, kit.pathChoose, "pathChoose")
        same(app.pathDefaultActionExecuted, kit.pathDefaultActionExecuted, "pathDefaultActionExecuted")
        same(app.pathNoFurtherExecution, kit.pathNoFurtherExecution, "pathNoFurtherExecution")
        same(app.pathDisabledStep, kit.pathDisabledStep, "pathDisabledStep")
        same(app.pathIteration(0), kit.pathIteration(0), "pathIteration")
        same(app.pathIteration(1), kit.pathIteration(1), "pathIteration")
        same(app.pathIteration(2), kit.pathIteration(2), "pathIteration")
        same(app.pathIteration(7), kit.pathIteration(7), "pathIteration")
        same(app.pathExecuted("Alpha"), kit.pathExecuted("Alpha"), "pathExecuted")
        same(app.pathViewChildTrace("Alpha"), kit.pathViewChildTrace("Alpha"), "pathViewChildTrace")
        same(app.pathViewChildTraceUnnamed, kit.pathViewChildTraceUnnamed, "pathViewChildTraceUnnamed")
        same(app.pathError("Alpha"), kit.pathError("Alpha"), "pathError")
        same(app.pathTemplateErrors, kit.pathTemplateErrors, "pathTemplateErrors")
        same(app.pathResult, kit.pathResult, "pathResult")
        same(app.pathStepNotExecuted, kit.pathStepNotExecuted, "pathStepNotExecuted")
        same(app.pathNotTriggered, kit.pathNotTriggered, "pathNotTriggered")
        same(app.pathNoLogbookEntries, kit.pathNoLogbookEntries, "pathNoLogbookEntries")
        same(app.pathNoVariablesChanged, kit.pathNoVariablesChanged, "pathNoVariablesChanged")
        same(app.pathUnableToFindConfig, kit.pathUnableToFindConfig, "pathUnableToFindConfig")
        same(app.pathEntity("Alpha"), kit.pathEntity("Alpha"), "pathEntity")
        same(app.chooseOption("Alpha"), kit.chooseOption("Alpha"), "chooseOption")
        same(app.noActionExecuted("Alpha"), kit.noActionExecuted("Alpha"), "noActionExecuted")
        same(app.defaultActionExecuted("Alpha"), kit.defaultActionExecuted("Alpha"), "defaultActionExecuted")
        same(app.actionExecuted("Alpha"), kit.actionExecuted("Alpha"), "actionExecuted")
        same(app.optionExecuted(0), kit.optionExecuted(0), "optionExecuted")
        same(app.optionExecuted(1), kit.optionExecuted(1), "optionExecuted")
        same(app.optionExecuted(2), kit.optionExecuted(2), "optionExecuted")
        same(app.optionExecuted(7), kit.optionExecuted(7), "optionExecuted")
        same(app.messageError("Alpha"), kit.messageError("Alpha"), "messageError")
        same(app.executeInParallel, kit.executeInParallel, "executeInParallel")
    }

    @Test func theTracesWordsAreTheKitsInEnglish2() {
        let app = app.traces
        let kit = kit.traces
        same(app.messageIf, kit.messageIf, "messageIf")
        same(app.messageChoose, kit.messageChoose, "messageChoose")
        same(app.stillRunning, kit.stillRunning, "stillRunning")
        same(app.debugged, kit.debugged, "debugged")
        same(app.finished("Alpha", "Beta"), kit.finished("Alpha", "Beta"), "finished")
        same(app.aborted("Alpha", "Beta"), kit.aborted("Alpha", "Beta"), "aborted")
        same(app.cancelled("Alpha", "Beta"), kit.cancelled("Alpha", "Beta"), "cancelled")
        same(
            app.stoppedFailedConditions("Alpha", "Beta"),
            kit.stoppedFailedConditions("Alpha", "Beta"),
            "stoppedFailedConditions"
        )
        same(app.stoppedFailedSingle("Alpha", "Beta"), kit.stoppedFailedSingle("Alpha", "Beta"), "stoppedFailedSingle")
        same(
            app.stoppedFailedMaxRuns("Alpha", "Beta"),
            kit.stoppedFailedMaxRuns("Alpha", "Beta"),
            "stoppedFailedMaxRuns"
        )
        same(app.stoppedError("Alpha", "Beta"), kit.stoppedError("Alpha", "Beta"), "stoppedError")
        same(
            app.stoppedUnknownReason("Alpha", "Beta", "Gamma"),
            kit.stoppedUnknownReason("Alpha", "Beta", "Gamma"),
            "stoppedUnknownReason"
        )
        same(app.evaluatedNotTriggered("Alpha"), kit.evaluatedNotTriggered("Alpha"), "evaluatedNotTriggered")
        same(app.notTriggered("Alpha"), kit.notTriggered("Alpha"), "notTriggered")
        same(app.disabled, kit.disabled, "disabled")
        same(app.showMoreItems(0), kit.showMoreItems(0), "showMoreItems")
        same(app.showMoreItems(1), kit.showMoreItems(1), "showMoreItems")
        same(app.showMoreItems(2), kit.showMoreItems(2), "showMoreItems")
        same(app.showMoreItems(7), kit.showMoreItems(7), "showMoreItems")
        same(app.triggeredBy("Alpha", "Beta", "Gamma"), kit.triggeredBy("Alpha", "Beta", "Gamma"), "triggeredBy")
        same(app.triggeredBy("Alpha", nil, "Gamma"), kit.triggeredBy("Alpha", nil, "Gamma"), "triggeredBy")
        same(app.triggeredBy(nil, "Beta", "Gamma"), kit.triggeredBy(nil, "Beta", "Gamma"), "triggeredBy")
        same(app.triggeredBy(nil, nil, "Gamma"), kit.triggeredBy(nil, nil, "Gamma"), "triggeredBy")
        same(app.pathErrorMessage("Alpha"), kit.pathErrorMessage("Alpha"), "pathErrorMessage")
        same(app.notAllEntriesRelatedAutomation, kit.notAllEntriesRelatedAutomation, "notAllEntriesRelatedAutomation")
        same(app.notAllEntriesRelatedScript, kit.notAllEntriesRelatedScript, "notAllEntriesRelatedScript")
        same(app.later("Alpha"), kit.later("Alpha"), "later")
        same(app.turned("Alpha"), kit.turned("Alpha"), "turned")
        same(app.waitOnComplete, kit.waitOnComplete, "waitOnComplete")
        same(app.waitOnTimeout, kit.waitOnTimeout, "waitOnTimeout")
        same(app.pickerStillRunning, kit.pickerStillRunning, "pickerStillRunning")
        same(app.pickerDebugged, kit.pickerDebugged, "pickerDebugged")
        same(app.pickerFinished("Alpha"), kit.pickerFinished("Alpha"), "pickerFinished")
        same(app.pickerAborted("Alpha"), kit.pickerAborted("Alpha"), "pickerAborted")
        same(app.pickerCancelled("Alpha"), kit.pickerCancelled("Alpha"), "pickerCancelled")
        same(app.pickerStoppedFailedConditions, kit.pickerStoppedFailedConditions, "pickerStoppedFailedConditions")
        same(app.pickerStoppedFailedSingle, kit.pickerStoppedFailedSingle, "pickerStoppedFailedSingle")
        same(app.pickerStoppedFailedMaxRuns, kit.pickerStoppedFailedMaxRuns, "pickerStoppedFailedMaxRuns")
        same(app.pickerStoppedError("Alpha", "Beta"), kit.pickerStoppedError("Alpha", "Beta"), "pickerStoppedError")
        same(
            app.pickerStoppedUnknownReason("Alpha"),
            kit.pickerStoppedUnknownReason("Alpha"),
            "pickerStoppedUnknownReason"
        )
        same(app.pickerNotTriggered, kit.pickerNotTriggered, "pickerNotTriggered")
    }

    @Test func theBlueprintsWordsAreTheKitsInEnglish1() {
        let app = app.blueprints
        let kit = kit.blueprints
        same(app.title, kit.title, "title")
        same(app.introduction, kit.introduction, "introduction")
        same(app.learnMore, kit.learnMore, "learnMore")
        same(app.typeAutomation, kit.typeAutomation, "typeAutomation")
        same(app.typeScript, kit.typeScript, "typeScript")
        same(app.typeAutomationPlural, kit.typeAutomationPlural, "typeAutomationPlural")
        same(app.typeScriptPlural, kit.typeScriptPlural, "typeScriptPlural")
        same(app.couldNotBeLoaded("Alpha"), kit.couldNotBeLoaded("Alpha"), "couldNotBeLoaded")
        same(app.usedCount(0), kit.usedCount(0), "usedCount")
        same(app.usedCount(1), kit.usedCount(1), "usedCount")
        same(app.usedCount(2), kit.usedCount(2), "usedCount")
        same(app.usedCount(7), kit.usedCount(7), "usedCount")
        same(app.inUseTitle, kit.inUseTitle, "inUseTitle")
        same(app.inUseText("Alpha"), kit.inUseText("Alpha"), "inUseText")
        same(app.inUseViewAutomations, kit.inUseViewAutomations, "inUseViewAutomations")
        same(app.inUseViewScripts, kit.inUseViewScripts, "inUseViewScripts")
        same(app.confirmDeleteTitle, kit.confirmDeleteTitle, "confirmDeleteTitle")
        same(app.confirmDeleteText("Alpha"), kit.confirmDeleteText("Alpha"), "confirmDeleteText")
        same(app.deleteCheckFailedTitle, kit.deleteCheckFailedTitle, "deleteCheckFailedTitle")
        same(app.deleteCheckFailed, kit.deleteCheckFailed, "deleteCheckFailed")
        same(app.deleteFailedTitle, kit.deleteFailedTitle, "deleteFailedTitle")
        same(app.importBlueprint, kit.importBlueprint, "importBlueprint")
        same(app.noBlueprints, kit.noBlueprints, "noBlueprints")
        same(app.createAutomation, kit.createAutomation, "createAutomation")
        same(app.createScript, kit.createScript, "createScript")
        same(app.createEmptyAutomation, kit.createEmptyAutomation, "createEmptyAutomation")
        same(
            app.createEmptyAutomationDescription,
            kit.createEmptyAutomationDescription,
            "createEmptyAutomationDescription"
        )
        same(app.createEmptyScript, kit.createEmptyScript, "createEmptyScript")
        same(app.createEmptyScriptDescription, kit.createEmptyScriptDescription, "createEmptyScriptDescription")
        same(app.createFromBlueprint, kit.createFromBlueprint, "createFromBlueprint")
        same(app.createFromBlueprintDescription, kit.createFromBlueprintDescription, "createFromBlueprintDescription")
        same(app.noMatchingBlueprints, kit.noMatchingBlueprints, "noMatchingBlueprints")
        same(app.viewAutomations, kit.viewAutomations, "viewAutomations")
        same(app.viewScripts, kit.viewScripts, "viewScripts")
        same(app.deleteBlueprint, kit.deleteBlueprint, "deleteBlueprint")
        same(app.shareBlueprint, kit.shareBlueprint, "shareBlueprint")
        same(app.shareBlueprintNoURL, kit.shareBlueprintNoURL, "shareBlueprintNoURL")
        same(app.reImportBlueprint, kit.reImportBlueprint, "reImportBlueprint")
        same(app.reImportBlueprintNoURL, kit.reImportBlueprintNoURL, "reImportBlueprintNoURL")
        same(app.reImportConfirmTitle, kit.reImportConfirmTitle, "reImportConfirmTitle")
        same(app.reImportConfirmAction, kit.reImportConfirmAction, "reImportConfirmAction")
        same(app.reImportSourceNotFound, kit.reImportSourceNotFound, "reImportSourceNotFound")
        same(app.reImportSaveError("Alpha"), kit.reImportSaveError("Alpha"), "reImportSaveError")
        same(app.reImportSuccess("Alpha"), kit.reImportSuccess("Alpha"), "reImportSuccess")
        same(app.discoverMore, kit.discoverMore, "discoverMore")
        same(app.search, kit.search, "search")
        same(app.noResults, kit.noResults, "noResults")
        same(app.loadFailed, kit.loadFailed, "loadFailed")
        same(app.importHeader, kit.importHeader, "importHeader")
        same(app.importName("Alpha"), kit.importName("Alpha"), "importName")
        same(app.importIntroduction, kit.importIntroduction, "importIntroduction")
        same(app.communityForums, kit.communityForums, "communityForums")
        same(app.address, kit.address, "address")
        same(app.rawBlueprint, kit.rawBlueprint, "rawBlueprint")
        same(app.rawBlueprintDescription, kit.rawBlueprintDescription, "rawBlueprintDescription")
    }

    @Test func theBlueprintsWordsAreTheKitsInEnglish2() {
        let app = app.blueprints
        let kit = kit.blueprints
        same(app.viewRawBlueprint, kit.viewRawBlueprint, "viewRawBlueprint")
        same(app.viewRawBlueprintLabel, kit.viewRawBlueprintLabel, "viewRawBlueprintLabel")
        same(app.preview, kit.preview, "preview")
        same(app.save, kit.save, "save")
        same(app.saveOverride, kit.saveOverride, "saveOverride")
        same(app.overrideTitle, kit.overrideTitle, "overrideTitle")
        same(app.overrideDescription, kit.overrideDescription, "overrideDescription")
        same(app.errorNoURL, kit.errorNoURL, "errorNoURL")
        same(app.sourceWarningTitle, kit.sourceWarningTitle, "sourceWarningTitle")
        same(app.sourceWarningDescription, kit.sourceWarningDescription, "sourceWarningDescription")
        same(app.unsupportedBlueprint, kit.unsupportedBlueprint, "unsupportedBlueprint")
        same(app.fileName, kit.fileName, "fileName")
        same(app.cancel, kit.cancel, "cancel")
        same(app.close, kit.close, "close")
        same(app.delete, kit.delete, "delete")
        same(app.ok, kit.ok, "ok")
        same(app.help, kit.help, "help")
        same(app.failed, kit.failed, "failed")
        same(app.noInputs, kit.noInputs, "noInputs")
        same(app.errorInBlueprint("Alpha"), kit.errorInBlueprint("Alpha"), "errorInBlueprint")
        same(app.sourceAuthor("Alpha"), kit.sourceAuthor("Alpha"), "sourceAuthor")
        same(app.sourceLocal, kit.sourceLocal, "sourceLocal")
        same(app.sourceCommunity, kit.sourceCommunity, "sourceCommunity")
        same(app.sourceHomeAssistant, kit.sourceHomeAssistant, "sourceHomeAssistant")
        same(app.fileNameHeader, kit.fileNameHeader, "fileNameHeader")
        same(app.inputs, kit.inputs, "inputs")
        same(app.notFound, kit.notFound, "notFound")
    }
}
