import HADashboardKit
import HADashboardRuntimeKit
import Shared

extension DashboardEditorStrings {
    private typealias Words = L10n.NativeHome.DashboardEditor

    /// The words of the dashboard editor in the user's language, from the app's translations.
    static var app: DashboardEditorStrings {
        let strings = DashboardEditorStrings()
        strings.undo = Words.undo
        strings.redo = Words.redo
        strings.refresh = Words.refresh
        strings.retry = L10n.retryLabel
        strings.cancel = L10n.cancelLabel
        strings.save = L10n.saveLabel
        strings.delete = L10n.delete
        strings.edit = L10n.editLabel
        strings.copy = L10n.copyLabel
        strings.cut = Words.cut
        strings.duplicate = Words.duplicate
        strings.ok = L10n.okLabel
        strings.leave = Words.leave
        strings.stay = Words.stay
        strings.successfullyDeleted = Words.successfullyDeleted
        strings.deletingFailed = Words.deletingFailed
        strings.failedToLoad = L10n.NativeHome.HomeEditing.failedToLoad
        strings.editDashboard = L10n.NativeHome.Menu.editDashboard
        strings.done = L10n.doneLabel
        strings.manageDashboards = Words.manageDashboards
        strings.manageResources = Words.manageResources
        strings.editTitle = Words.editTitle
        strings.titleHeader = Words.titleHeader
        strings.titleExplanation = Words.titleExplanation
        strings.title = Words.title
        strings.yamlUnsupported = Words.yamlUnsupported
        strings.failedToApply = { Words.failedToApply($0) }
        strings.savingFailed = Words.savingFailed
        strings.savingFailedExplanation = Words.savingFailedExplanation
        strings.changedElsewhere = Words.changedElsewhere
        strings.keepMine = Words.keepMine
        strings.unsavedChanges = Words.unsavedChanges
        strings.confirmCancel = Words.confirmCancel
        strings.leaveExplanation = Words.leaveExplanation
        strings.addCard = Words.addCard
        strings.editCard = Words.editCard
        strings.paste = Words.paste
        strings.moveToView = Words.moveToView
        strings.changePosition = Words.changePosition
        strings.moveBack = Words.moveBack
        strings.moveForward = Words.moveForward
        strings.moveUp = Words.moveUp
        strings.moveDown = Words.moveDown
        strings.moveLeft = Words.moveLeft
        strings.moveRight = Words.moveRight
        strings.moreOptions = Words.moreOptions
        strings.cardCopied = Words.cardCopied
        strings.cardCut = Words.cardCut
        strings.cardPasteError = Words.cardPasteError
        strings.cardReplaced = Words.cardReplaced
        strings.changePositionText = Words.changePositionText
        strings.moveToSidebar = Words.moveToSidebar
        strings.moveToMainColumn = Words.moveToMainColumn
        strings.pasteFromClipboard = Words.pasteFromClipboard
        strings.typeRequired = Words.typeRequired
        strings.invalidYAML = Words.invalidYaml
        strings.configuration = Words.configuration
        strings.preview = Words.preview
        strings.moveCardHeader = Words.moveCardHeader
        strings.moveCardStrategyTitle = Words.moveCardStrategyTitle
        strings.moveCardStrategyText = Words.moveCardStrategyText
        strings.moveCardSuccess = Words.moveCardSuccess
        strings.moveCardError = Words.moveCardError
        strings.dashboard = Words.dashboard
        strings.overview = L10n.NativeHome.Dashboards.Management.PanelTitles.lovelace
        strings.viewsHeading = { Words.viewsHeading($0) }
        strings.noConfig = Words.noConfig
        strings.noViews = Words.noViews
        strings.strategyView = Words.strategyView
        strings.addBadge = Words.addBadge
        strings.editBadge = Words.editBadge
        strings.badgeCopied = Words.badgeCopied
        strings.badgeCut = Words.badgeCut
        strings.badgePasteError = Words.badgePasteError
        strings.createSection = Words.createSection
        strings.manualSection = Words.manualSection
        strings.pasteSection = Words.pasteSection
        strings.sectionSettings = Words.sectionSettings
        strings.automaticSection = Words.automaticSection
        strings.defaultSectionTitle = L10n.NativeHome.Dashboards.Management.defaultSectionTitle
        strings.sectionCopied = Words.sectionCopied
        strings.sectionCut = Words.sectionCut
        strings.sectionPasteError = Words.sectionPasteError
        strings.deleteSection = Words.deleteSection
        strings.deleteSectionText = Words.deleteSectionText
        strings.importedCards = Words.importedCards
        strings.importedCardsDescription = Words.importedCardsDescription
        strings.addTitle = Words.addTitle
        strings.addFooter = Words.addFooter
        strings.defaultTitle = Words.defaultTitle
        strings.viewConfiguration = Words.viewConfiguration
        strings.namedViewConfiguration = { Words.namedViewConfiguration($0) }
        strings.addView = Words.addView
        strings.editView = Words.editView
        strings.deleteView = Words.deleteView
        strings.moveViewLeft = Words.moveViewLeft
        strings.moveViewRight = Words.moveViewRight
        strings.layout = Words.layout
        strings.layoutNames = [
            HADashboardViewType.sections.rawValue: Words.Layouts.sections,
            HADashboardViewType.masonry.rawValue: Words.Layouts.masonry,
            HADashboardViewType.sidebar.rawValue: Words.Layouts.sidebar,
            HADashboardViewType.panel.rawValue: Words.Layouts.panel,
        ]
        strings.showIconAndTitle = Words.showIconAndTitle
        strings.showIconAndTitleHelper = Words.showIconAndTitleHelper
        strings.subview = Words.subview
        strings.subviewHelper = Words.subviewHelper
        strings.url = Words.url
        strings.urlHelper = Words.urlHelper
        strings.icon = Words.icon
        strings.theme = Words.theme
        strings.sectionsSettings = Words.sectionsSettings
        strings.maxColumns = Words.maxColumns
        strings.densePlacement = Words.densePlacement
        strings.densePlacementHelper = Words.densePlacementHelper
        strings.topMargin = Words.topMargin
        strings.topMarginHelper = Words.topMarginHelper
        strings.layoutCannotChange = Words.layoutCannotChange
        strings.sameURL = Words.sameUrl
        strings.invalidURL = Words.invalidUrl
        strings.numberURL = Words.numberUrl
        strings.unnamedView = Words.unnamedView
        strings.deleteNamedView = { name, content in
            switch content {
            case .card: Words.DeleteNamedView.cards(name)
            case .section: Words.DeleteNamedView.sections(name)
            default: Words.DeleteNamedView.only(name)
            }
        }
        strings.deleteUnnamedView = { content in
            switch content {
            case .card: Words.DeleteUnnamedView.cards
            case .section: Words.DeleteUnnamedView.sections
            default: Words.DeleteUnnamedView.only
            }
        }
        strings.panelShowsOneCard = Words.panelShowsOneCard
        strings.strategyViewNote = Words.strategyViewNote
        strings.takeControlOnlyEmpty = Words.takeControlOnlyEmpty
        strings.editAutomaticSection = Words.editAutomaticSection
        strings.convertToManual = Words.convertToManual
        strings.convertToManualText = Words.convertToManualText
        strings.convertToManualConfirm = Words.convertToManualConfirm
        strings.convertToManualError = Words.convertToManualError
        strings.moveSectionHeader = Words.moveSectionHeader
        strings.moveSectionErrorTitle = Words.moveSectionErrorTitle
        strings.moveSectionErrorText = Words.moveSectionErrorText
        strings.moveSectionSuccess = Words.moveSectionSuccess
        strings.moveSectionError = Words.moveSectionError
        strings.moveToDashboard = Words.moveToDashboard
        strings.chooseDashboard = Words.chooseDashboard
        strings.moveViewSuccess = Words.moveViewSuccess
        strings.moveViewError = Words.moveViewError
        strings.moveViewToStrategy = Words.moveViewToStrategy
        strings.dashboardConfigFailed = Words.dashboardConfigFailed
        return strings
    }
}
