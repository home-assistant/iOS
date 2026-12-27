import HADashboardKit
import HADashboardRuntimeKit
import Shared

extension DashboardEditorStrings {
    private typealias Words = L10n.NativeHome.DashboardEditor

    /// The words of the dashboard editor in the user's language, from the app's translations.
    static var app: DashboardEditorStrings {
        let strings = DashboardEditorStrings()
        strings.undo = FrontendStrings.uiCommonUndo
        strings.redo = FrontendStrings.uiCommonRedo
        strings.refresh = FrontendStrings.uiPanelConfigLogsRefresh
        strings.retry = L10n.retryLabel
        strings.cancel = L10n.cancelLabel
        strings.save = L10n.saveLabel
        strings.delete = L10n.delete
        strings.edit = L10n.editLabel
        strings.copy = L10n.copyLabel
        strings.cut = FrontendStrings.uiPanelLovelaceEditorEditCardCut
        strings.duplicate = FrontendStrings.uiCommonDuplicate
        strings.ok = L10n.okLabel
        strings.leave = FrontendStrings.uiPanelConfigAutomationEditorTriggersTypeZoneLeave
        strings.stay = FrontendStrings.uiCommonStay
        strings.successfullyDeleted = FrontendStrings.uiCommonSuccessfullyDeleted
        strings.deletingFailed = FrontendStrings.uiCommonDeletingFailed
        strings.failedToLoad = L10n.NativeHome.HomeEditing.failedToLoad
        strings.editDashboard = FrontendStrings.uiPanelLovelaceMenuConfigureUi
        strings.done = L10n.doneLabel
        strings.manageDashboards = FrontendStrings.uiPanelLovelaceEditorMenuManageDashboards
        strings.manageResources = FrontendStrings.uiPanelLovelaceEditorMenuManageResources
        strings.editTitle = FrontendStrings.uiPanelLovelaceEditorEditLovelaceEditTitle
        strings.titleHeader = FrontendStrings.uiPanelLovelaceEditorEditLovelaceHeader
        strings.titleExplanation = FrontendStrings.uiPanelLovelaceEditorEditLovelaceExplanation
        strings.title = FrontendStrings.uiPanelLovelaceEditorEditLovelaceTitle
        strings.yamlUnsupported = FrontendStrings.uiPanelLovelaceEditorYamlUnsupported
        strings.failedToApply = { FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceEditorUndoRedoFailedToApplyChanges,
            ["error": $0]
        ) }
        strings.savingFailed = FrontendStrings.uiPanelLovelaceEditorEditViewSavingFailed
        strings.savingFailedExplanation = Words.savingFailedExplanation
        strings.changedElsewhere = FrontendStrings.uiPanelLovelaceExternallyUpdatedToastMessage
        strings.keepMine = Words.keepMine
        strings.unsavedChanges = FrontendStrings.uiPanelLovelaceEditorEditCardUnsavedChanges
        strings.confirmCancel = FrontendStrings.uiPanelLovelaceEditorEditCardConfirmCancel
        strings.leaveExplanation = Words.leaveExplanation
        strings.addCard = FrontendStrings.uiPanelLovelaceEditorEditCardAdd
        strings.editCard = FrontendStrings.uiPanelLovelaceEditorEditCardEditLabel
        strings.paste = FrontendStrings.uiPanelLovelaceEditorSectionPaste
        strings.moveToView = FrontendStrings.uiPanelLovelaceEditorEditViewMoveToView
        strings.changePosition = FrontendStrings.uiPanelLovelaceEditorEditCardChangePosition
        strings.moveBack = FrontendStrings.uiPanelLovelaceEditorEditCardDecreasePosition
        strings.moveForward = FrontendStrings.uiPanelLovelaceEditorEditCardIncreasePosition
        strings.moveUp = FrontendStrings.uiCommonMoveUp
        strings.moveDown = FrontendStrings.uiCommonMoveDown
        strings.moveLeft = FrontendStrings.uiComponentsResizeHandleMoveLeft
        strings.moveRight = FrontendStrings.uiComponentsResizeHandleMoveRight
        strings.moreOptions = FrontendStrings.uiPanelLovelaceEditorEditCardOptions
        strings.cardCopied = FrontendStrings.uiPanelLovelaceEditorEditCardCopiedToClipboard
        strings.cardCut = FrontendStrings.uiPanelLovelaceEditorEditCardCutToClipboard
        strings.cardPasteError = FrontendStrings.uiPanelLovelaceEditorEditCardPasteError
        strings.cardReplaced = FrontendStrings.uiPanelLovelaceEditorEditCardReplaced
        strings.changePositionText = FrontendStrings.uiPanelLovelaceEditorChangePositionText
        strings.moveToSidebar = Words.moveToSidebar
        strings.moveToMainColumn = Words.moveToMainColumn
        strings.pasteFromClipboard = FrontendStrings.uiPanelLovelaceEditorCardGenericPaste
        strings.typeRequired = Words.typeRequired
        strings.invalidYAML = Words.invalidYaml
        strings.configuration = FrontendStrings.uiPanelConfigToolsTabsYamlTitle
        strings.preview = FrontendStrings.uiPanelLovelaceEditorEditSectionPreview
        strings.moveCardHeader = FrontendStrings.uiPanelLovelaceEditorMoveCardHeader
        strings.moveCardStrategyTitle = FrontendStrings.uiPanelLovelaceEditorMoveCardStrategyErrorTitle
        strings.moveCardStrategyText = FrontendStrings.uiPanelLovelaceEditorMoveCardStrategyErrorTextStrategy
        strings.moveCardSuccess = FrontendStrings.uiPanelLovelaceEditorMoveCardSuccess
        strings.moveCardError = FrontendStrings.uiPanelLovelaceEditorMoveCardError
        strings.dashboard = FrontendStrings.uiPanelLovelaceEditorSelectViewDashboardLabel
        strings.overview = FrontendStrings.panelStates
        strings.viewsHeading = { FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceEditorSelectViewViewsHeading,
            ["dashboard": $0]
        ) }
        strings.noConfig = FrontendStrings.uiPanelLovelaceEditorSelectViewNoConfig
        strings.noViews = FrontendStrings.uiPanelLovelaceEditorSelectViewNoViews
        strings.strategyView = FrontendStrings.uiPanelLovelaceEditorSelectViewStrategyType
        strings.addBadge = FrontendStrings.uiPanelLovelaceEditorSectionAddBadge
        strings.editBadge = FrontendStrings.uiPanelLovelaceEditorBadgesEdit
        strings.badgeCopied = FrontendStrings.uiPanelLovelaceEditorEditBadgeCopiedToClipboard
        strings.badgeCut = FrontendStrings.uiPanelLovelaceEditorEditBadgeCutToClipboard
        strings.badgePasteError = FrontendStrings.uiPanelLovelaceEditorEditBadgePasteError
        strings.createSection = FrontendStrings.uiPanelLovelaceEditorSectionCreateSection
        strings.manualSection = FrontendStrings.uiPanelLovelaceEditorCreateSectionManual
        strings.pasteSection = FrontendStrings.uiPanelLovelaceEditorCreateSectionPaste
        strings.sectionSettings = FrontendStrings.uiPanelLovelaceEditorEditSectionHeader
        strings.automaticSection = FrontendStrings.uiPanelLovelaceEditorSectionAutomatic
        strings.defaultSectionTitle = FrontendStrings.uiPanelLovelaceEditorSectionDefaultSectionTitle
        strings.sectionCopied = FrontendStrings.uiPanelLovelaceEditorSectionCopiedToClipboard
        strings.sectionCut = FrontendStrings.uiPanelLovelaceEditorSectionCutToClipboard
        strings.sectionPasteError = FrontendStrings.uiPanelLovelaceEditorSectionPasteError
        strings.deleteSection = FrontendStrings.uiPanelLovelaceEditorDeleteSectionTitle
        strings.deleteSectionText = FrontendStrings.uiPanelLovelaceEditorDeleteSectionText
        strings.importedCards = FrontendStrings.uiPanelLovelaceEditorSectionImportedCardsTitle
        strings.importedCardsDescription = FrontendStrings.uiPanelLovelaceEditorSectionImportedCardsDescription
        strings.addTitle = FrontendStrings.uiPanelLovelaceEditorEditViewHeaderAddTitle
        strings.addFooter = FrontendStrings.uiPanelLovelaceEditorEditViewFooterAdd
        strings.defaultTitle = Words.defaultTitle
        strings.viewConfiguration = FrontendStrings.uiPanelLovelaceEditorEditViewHeader
        strings.namedViewConfiguration = { FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceEditorEditViewHeaderName,
            ["name": $0]
        ) }
        strings.addView = FrontendStrings.uiPanelLovelaceEditorEditViewAdd
        strings.editView = FrontendStrings.uiPanelLovelaceEditorEditViewEdit
        strings.deleteView = FrontendStrings.uiPanelLovelaceEditorEditViewDelete
        strings.moveViewLeft = FrontendStrings.uiPanelLovelaceEditorEditViewMoveLeft
        strings.moveViewRight = FrontendStrings.uiPanelLovelaceEditorEditViewMoveRight
        strings.layout = FrontendStrings.uiPanelLovelaceEditorEditViewHeaderSettingsLayout
        strings.layoutNames = [
            HADashboardViewType.sections.rawValue: FrontendStrings.uiPanelLovelaceEditorEditViewTypesSections,
            HADashboardViewType.masonry.rawValue: FrontendStrings.uiPanelLovelaceEditorEditViewTypesMasonry,
            HADashboardViewType.sidebar.rawValue: FrontendStrings.uiPanelLovelaceEditorEditViewTypesSidebar,
            HADashboardViewType.panel.rawValue: FrontendStrings.uiPanelLovelaceEditorEditViewTypesPanel,
        ]
        strings.showIconAndTitle = FrontendStrings.uiPanelLovelaceEditorEditViewShowIconAndTitle
        strings.showIconAndTitleHelper = FrontendStrings.uiPanelLovelaceEditorEditViewShowIconAndTitleHelper
        strings.subview = FrontendStrings.uiPanelLovelaceEditorEditViewSubview
        strings.subviewHelper = FrontendStrings.uiPanelLovelaceEditorEditViewSubviewHelper
        strings.url = FrontendStrings.uiPanelLovelaceEditorCardGenericUrl
        strings.urlHelper = FrontendStrings.uiPanelLovelaceEditorEditViewPathHelper
        strings.icon = FrontendStrings.uiPanelLovelaceEditorCardGenericIcon
        strings.theme = FrontendStrings.uiPanelLovelaceEditorCardGenericTheme
        strings.sectionsSettings = FrontendStrings.uiPanelLovelaceEditorEditViewSectionSpecifics
        strings.maxColumns = FrontendStrings.uiPanelLovelaceEditorEditViewMaxColumns
        strings.densePlacement = FrontendStrings.uiPanelLovelaceEditorEditViewDenseSectionPlacement
        strings.densePlacementHelper = FrontendStrings.uiPanelLovelaceEditorEditViewDenseSectionPlacementHelper
        strings.topMargin = FrontendStrings.uiPanelLovelaceEditorEditViewTopMargin
        strings.topMarginHelper = FrontendStrings.uiPanelLovelaceEditorEditViewTopMarginHelper
        strings.layoutCannotChange = FrontendStrings.uiPanelLovelaceEditorEditViewSectionToCardNotSupported
        strings.sameURL = FrontendStrings.uiPanelLovelaceEditorEditViewErrorSameUrl
        strings.invalidURL = FrontendStrings.uiPanelLovelaceEditorEditViewErrorInvalidPath
        strings.numberURL = FrontendStrings.uiPanelLovelaceEditorEditViewErrorNumber
        strings.unnamedView = FrontendStrings.uiPanelLovelaceViewsUnnamedView
        strings.deleteNamedView = { name, content in
            switch content {
            case .card: FrontendStrings.format(FrontendStrings.uiPanelLovelaceViewsDeleteNamedViewCards, ["name": name])
            case .section: FrontendStrings.format(
                    FrontendStrings.uiPanelLovelaceViewsDeleteNamedViewSections,
                    ["name": name]
                )
            default: FrontendStrings.format(FrontendStrings.uiPanelLovelaceViewsDeleteNamedViewOnly, ["name": name])
            }
        }
        strings.deleteUnnamedView = { content in
            switch content {
            case .card: FrontendStrings.uiPanelLovelaceViewsDeleteUnnamedViewCards
            case .section: FrontendStrings.uiPanelLovelaceViewsDeleteUnnamedViewSections
            default: FrontendStrings.uiPanelLovelaceViewsDeleteUnnamedViewOnly
            }
        }
        strings.panelShowsOneCard = FrontendStrings.uiPanelLovelaceEditorViewPanelModeWarningMultipleCards
        strings.strategyViewNote = Words.strategyViewNote
        strings.takeControlOnlyEmpty = Words.takeControlOnlyEmpty
        strings.editAutomaticSection = FrontendStrings.uiPanelLovelaceEditorSectionEditAutomatic
        strings.convertToManual = FrontendStrings.uiPanelLovelaceEditorSectionConvertToManual
        strings.convertToManualText = FrontendStrings.uiPanelLovelaceEditorSectionConvertToManualText
        strings.convertToManualConfirm = FrontendStrings.uiPanelLovelaceEditorSectionConvertToManualConfirm
        strings.convertToManualError = FrontendStrings.uiPanelLovelaceEditorSectionConvertToManualError
        strings.moveSectionHeader = FrontendStrings.uiPanelLovelaceEditorMoveSectionHeader
        strings.moveSectionErrorTitle = FrontendStrings.uiPanelLovelaceEditorMoveSectionErrorTitle
        strings.moveSectionErrorText = FrontendStrings.uiPanelLovelaceEditorMoveSectionErrorText
        strings.moveSectionSuccess = FrontendStrings.uiPanelLovelaceEditorMoveSectionSuccess
        strings.moveSectionError = FrontendStrings.uiPanelLovelaceEditorMoveSectionError
        strings.moveToDashboard = FrontendStrings.uiPanelLovelaceEditorEditViewMoveToDashboard
        strings.chooseDashboard = FrontendStrings.uiPanelLovelaceEditorSelectDashboardHeader
        strings.moveViewSuccess = FrontendStrings.uiPanelLovelaceEditorSelectDashboardSuccess
        strings.moveViewError = FrontendStrings.uiPanelLovelaceEditorSelectDashboardMoveFailed
        strings.moveViewToStrategy = FrontendStrings.uiPanelLovelaceEditorSelectDashboardCannotMoveToStrategy
        strings.dashboardConfigFailed = FrontendStrings.uiPanelLovelaceEditorSelectDashboardGetConfigFailed
        return strings
    }
}
