import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Automations.Blueprints

extension AutomationsBlueprintStrings {
    /// The blueprints' words in the user's language, from the app's translations.
    static var app: AutomationsBlueprintStrings {
        var strings = AutomationsBlueprintStrings()
        strings.title = Words.title
        strings.introduction = Words.introduction
        strings.learnMore = Words.learnMore
        strings.typeAutomation = Words.typeAutomation
        strings.typeScript = Words.typeScript
        strings.typeAutomationPlural = Words.typeAutomationPlural
        strings.typeScriptPlural = Words.typeScriptPlural
        strings.couldNotBeLoaded = { Words.couldNotBeLoaded($0) }
        strings.usedCount = { count in
            count == 0 ? Words.UsedCount.zero : count == 1 ? Words.UsedCount.one : Words.UsedCount.other(count)
        }
        strings.inUseTitle = Words.inUseTitle
        strings.inUseText = { Words.inUseText($0) }
        strings.inUseViewAutomations = Words.inUseViewAutomations
        strings.inUseViewScripts = Words.inUseViewScripts
        strings.confirmDeleteTitle = Words.confirmDeleteTitle
        strings.confirmDeleteText = { Words.confirmDeleteText($0) }
        strings.deleteCheckFailedTitle = Words.deleteCheckFailedTitle
        strings.deleteCheckFailed = Words.deleteCheckFailed
        strings.deleteFailedTitle = Words.deleteFailedTitle
        strings.importBlueprint = Words.importBlueprint
        strings.noBlueprints = Words.noBlueprints
        strings.createAutomation = Words.createAutomation
        strings.createScript = Words.createScript
        strings.createEmptyAutomation = Words.createEmptyAutomation
        strings.createEmptyAutomationDescription = Words.createEmptyAutomationDescription
        strings.createEmptyScript = Words.createEmptyScript
        strings.createEmptyScriptDescription = Words.createEmptyScriptDescription
        strings.createFromBlueprint = Words.createFromBlueprint
        strings.createFromBlueprintDescription = Words.createFromBlueprintDescription
        strings.noMatchingBlueprints = Words.noMatchingBlueprints
        strings.viewAutomations = Words.viewAutomations
        strings.viewScripts = Words.viewScripts
        strings.deleteBlueprint = Words.deleteBlueprint
        strings.shareBlueprint = Words.shareBlueprint
        strings.shareBlueprintNoURL = Words.shareBlueprintNoUrl
        strings.reImportBlueprint = Words.reImportBlueprint
        strings.reImportBlueprintNoURL = Words.reImportBlueprintNoUrl
        strings.reImportConfirmTitle = Words.reImportConfirmTitle
        strings.reImportConfirmAction = Words.reImportConfirmAction
        strings.reImportSourceNotFound = Words.reImportSourceNotFound
        strings.reImportSaveError = { Words.reImportSaveError($0) }
        strings.reImportSuccess = { Words.reImportSuccess($0) }
        strings.discoverMore = Words.discoverMore
        strings.search = Words.search
        strings.noResults = Words.noResults
        strings.loadFailed = Words.loadFailed
        strings.importHeader = Words.importHeader
        strings.importName = { Words.importName($0) }
        strings.importIntroduction = Words.importIntroduction
        strings.communityForums = Words.communityForums
        strings.address = Words.address
        strings.rawBlueprint = Words.rawBlueprint
        strings.rawBlueprintDescription = Words.rawBlueprintDescription
        strings.viewRawBlueprint = Words.viewRawBlueprint
        strings.viewRawBlueprintLabel = Words.viewRawBlueprintLabel
        strings.preview = Words.preview
        strings.save = Words.save
        strings.saveOverride = Words.saveOverride
        strings.overrideTitle = Words.overrideTitle
        strings.overrideDescription = Words.overrideDescription
        strings.errorNoURL = Words.errorNoUrl
        strings.sourceWarningTitle = Words.sourceWarningTitle
        strings.sourceWarningDescription = Words.sourceWarningDescription
        strings.unsupportedBlueprint = Words.unsupportedBlueprint
        strings.fileName = Words.fileName
        strings.cancel = Words.cancel
        strings.close = Words.close
        strings.delete = Words.delete
        strings.ok = Words.ok
        strings.help = Words.help
        strings.failed = Words.failed
        strings.noInputs = Words.noInputs
        strings.errorInBlueprint = { Words.errorInBlueprint($0) }
        strings.sourceAuthor = { Words.sourceAuthor($0) }
        strings.sourceLocal = Words.sourceLocal
        strings.sourceCommunity = Words.sourceCommunity
        strings.sourceHomeAssistant = Words.sourceHomeAssistant
        strings.fileNameHeader = Words.fileNameHeader
        strings.inputs = Words.inputs
        strings.notFound = Words.notFound
        return strings
    }
}
