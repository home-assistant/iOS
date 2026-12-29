import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Automations.Blueprints

extension AutomationsBlueprintStrings {
    /// The blueprints' words in the user's language, from the app's translations.
    static var app: AutomationsBlueprintStrings {
        var strings = AutomationsBlueprintStrings()
        strings.title = FrontendStrings.uiPanelConfigBlueprintCaption
        strings.introduction = FrontendStrings.uiPanelConfigBlueprintOverviewIntroduction
        strings.learnMore = FrontendStrings.uiPanelConfigBlueprintOverviewLearnMore
        strings.typeAutomation = FrontendStrings.uiPanelConfigBlueprintOverviewTypesAutomation
        strings.typeScript = FrontendStrings.uiPanelConfigBlueprintOverviewTypesScript
        strings.typeAutomationPlural = FrontendStrings.uiPanelConfigBlueprintOverviewTypesPluralAutomation
        strings.typeScriptPlural = FrontendStrings.uiPanelConfigBlueprintOverviewTypesPluralScript
        strings.couldNotBeLoaded = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBlueprintOverviewError,
            ["path": $0]
        ) }
        strings.usedCount = { count in
            FrontendStrings.format(FrontendStrings.uiPanelConfigBlueprintOverviewUsedCount, ["count": count])
        }
        strings.inUseTitle = FrontendStrings.uiPanelConfigBlueprintOverviewBlueprintInUseTitle
        strings.inUseText = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBlueprintOverviewBlueprintInUseText,
            ["type": $0, "list": ""]
        ).trimmingCharacters(in: .whitespaces) }
        strings.inUseViewAutomations = FrontendStrings.uiPanelConfigBlueprintOverviewBlueprintInUseViewAutomation
        strings.inUseViewScripts = FrontendStrings.uiPanelConfigBlueprintOverviewBlueprintInUseViewScript
        strings.confirmDeleteTitle = FrontendStrings.uiPanelConfigBlueprintOverviewConfirmDeleteTitle
        strings.confirmDeleteText = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBlueprintOverviewConfirmDeleteText,
            ["name": $0]
        ) }
        strings.deleteCheckFailedTitle = FrontendStrings.uiPanelConfigBlueprintOverviewDeleteCheckFailedTitle
        strings.deleteCheckFailed = FrontendStrings.uiPanelConfigBlueprintOverviewDeleteCheckFailed
        strings.deleteFailedTitle = FrontendStrings.uiPanelConfigBlueprintOverviewDeleteFailedTitle
        strings.importBlueprint = FrontendStrings.uiPanelConfigBlueprintOverviewAddBlueprint
        strings.noBlueprints = FrontendStrings.uiPanelConfigAutomationEditorBlueprintNoBlueprints
        strings.createAutomation = FrontendStrings.uiPanelConfigBlueprintOverviewCreateAutomation
        strings.createScript = FrontendStrings.uiPanelConfigBlueprintOverviewCreateScript
        strings.createEmptyAutomation = FrontendStrings.uiPanelConfigAutomationDialogNewCreateEmpty
        strings.createEmptyAutomationDescription = FrontendStrings
            .uiPanelConfigAutomationDialogNewCreateEmptyDescription
        strings.createEmptyScript = FrontendStrings.uiPanelConfigScriptDialogNewCreateEmpty
        strings.createEmptyScriptDescription = FrontendStrings.uiPanelConfigScriptDialogNewCreateEmptyDescription
        strings.createFromBlueprint = FrontendStrings.uiPanelConfigAutomationDialogNewCreateBlueprint
        strings.createFromBlueprintDescription = FrontendStrings
            .uiPanelConfigAutomationDialogNewCreateBlueprintDescription
        strings.noMatchingBlueprints = FrontendStrings.uiPanelConfigAutomationDialogNewNoBlueprintsMatchSearch
        strings.viewAutomations = FrontendStrings.uiPanelConfigBlueprintOverviewViewAutomation
        strings.viewScripts = FrontendStrings.uiPanelConfigBlueprintOverviewViewScript
        strings.deleteBlueprint = FrontendStrings.uiPanelConfigBlueprintOverviewDeleteBlueprint
        strings.shareBlueprint = FrontendStrings.uiPanelConfigBlueprintOverviewShareBlueprint
        strings.shareBlueprintNoURL = FrontendStrings.uiPanelConfigBlueprintOverviewShareBlueprintNoUrl
        strings.reImportBlueprint = FrontendStrings.uiPanelConfigBlueprintOverviewReImportBlueprint
        strings.reImportBlueprintNoURL = FrontendStrings.uiPanelConfigBlueprintOverviewReImportBlueprintNoUrl
        strings.reImportConfirmTitle = FrontendStrings.uiPanelConfigBlueprintOverviewReImportConfirmTitle
        strings.reImportConfirmAction = FrontendStrings.uiPanelConfigBlueprintOverviewReImportConfirmAction
        strings.reImportSourceNotFound = FrontendStrings.uiPanelConfigBlueprintOverviewReImportErrorSourceNotFound
        strings.reImportSaveError = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBlueprintOverviewReImportErrorSave,
            ["error": $0]
        ) }
        strings.reImportSuccess = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBlueprintOverviewReImportSuccess,
            ["name": $0]
        ) }
        strings.discoverMore = FrontendStrings.uiPanelConfigBlueprintOverviewDiscoverMore
        strings.search = FrontendStrings.uiPanelLovelaceEditorCardGenericSearch
        strings.noResults = Words.noResults
        strings.loadFailed = Words.loadFailed
        strings.importHeader = FrontendStrings.uiPanelConfigBlueprintAddHeader
        strings.importName = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigBlueprintAddImportHeader,
            ["name": $0]
        ) }
        strings.importIntroduction = FrontendStrings.uiPanelConfigBlueprintAddImportIntroduction
        strings.communityForums = FrontendStrings.uiPanelConfigBlueprintAddCommunityForums
        strings.address = FrontendStrings.uiPanelConfigBlueprintAddUrl
        strings.rawBlueprint = FrontendStrings.uiPanelConfigBlueprintAddRawBlueprint
        strings.rawBlueprintDescription = FrontendStrings.uiPanelConfigBlueprintAddRawBlueprintDescription
        strings.viewRawBlueprint = FrontendStrings.uiPanelConfigBlueprintAddViewRawBlueprint
        strings.viewRawBlueprintLabel = FrontendStrings.uiPanelConfigBlueprintAddViewRawBlueprintLabel
        strings.preview = FrontendStrings.uiPanelConfigBlueprintAddImportBtn
        strings.save = FrontendStrings.uiPanelConfigBlueprintAddSaveBtn
        strings.saveOverride = FrontendStrings.uiPanelConfigBlueprintAddSaveBtnOverride
        strings.overrideTitle = FrontendStrings.uiPanelConfigBlueprintAddOverrideTitle
        strings.overrideDescription = FrontendStrings.uiPanelConfigBlueprintAddOverrideDescription
        strings.errorNoURL = FrontendStrings.uiPanelConfigBlueprintAddErrorNoUrl
        strings.sourceWarningTitle = FrontendStrings.uiPanelConfigBlueprintAddSourceWarningTitle
        strings.sourceWarningDescription = FrontendStrings.uiPanelConfigBlueprintAddSourceWarningDescription
        strings.unsupportedBlueprint = FrontendStrings.uiPanelConfigBlueprintAddUnsupportedBlueprint
        strings.fileName = FrontendStrings.uiPanelConfigBlueprintAddFileName
        strings.cancel = FrontendStrings.uiCommonCancel
        strings.close = FrontendStrings.uiCommonClose
        strings.delete = FrontendStrings.uiCommonDelete
        strings.ok = FrontendStrings.uiCommonOk
        strings.help = FrontendStrings.uiCommonHelp
        strings.failed = Words.failed
        strings.noInputs = FrontendStrings.uiPanelConfigAutomationEditorBlueprintNoInputs
        strings.errorInBlueprint = { Words.errorInBlueprint($0) }
        strings.sourceAuthor = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationDialogNewBlueprintSourceAuthor,
            ["author": $0]
        ) }
        strings.sourceLocal = FrontendStrings.uiPanelConfigAutomationDialogNewBlueprintSourceLocal
        strings.sourceCommunity = FrontendStrings.uiPanelConfigAutomationDialogNewBlueprintSourceCommunity
        strings.sourceHomeAssistant = FrontendStrings.uiPanelConfigAutomationDialogNewBlueprintSourceHomeassistant
        strings.fileNameHeader = FrontendStrings.uiPanelConfigBlueprintOverviewHeadersFileName
        strings.inputs = FrontendStrings.uiPanelConfigHelpersDialogCategoriesInput
        strings.notFound = Words.notFound
        return strings
    }
}
