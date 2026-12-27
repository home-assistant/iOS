import HADashboardPanelsKit
import Shared

extension DashboardsManagementStrings {
    /// The dashboards' and their resources' pages' words in the user's language, from the app's translations.
    static var app: DashboardsManagementStrings {
        var strings = DashboardsManagementStrings()
        strings.caption = FrontendStrings.uiPanelConfigLovelaceDashboardsCaption
        strings.builtIn = FrontendStrings.uiPanelConfigLovelaceDashboardsPickerTypeBuiltIn
        strings.userCreated = FrontendStrings.uiPanelConfigLovelaceDashboardsPickerTypeUserCreated
        strings.defaultBadge = FrontendStrings.uiPanelConfigLovelaceDashboardsPickerHeadersDefault
        strings.defaultDashboard = FrontendStrings.uiPanelConfigLovelaceDashboardsDefaultDashboard
        strings.yaml = FrontendStrings.uiPanelConfigLovelaceDashboardsConfModeYaml
        strings.adminOnly = FrontendStrings.uiPanelConfigLovelaceDashboardsDetailRequireAdmin
        strings.inSidebar = FrontendStrings.uiPanelConfigLovelaceDashboardsPickerHeadersSidebar
        strings.open = FrontendStrings.uiPanelConfigLovelaceDashboardsPickerOpen
        strings.edit = FrontendStrings.uiPanelConfigLovelaceDashboardsPickerEdit
        strings.duplicate = FrontendStrings.uiCommonDuplicate
        strings.delete = FrontendStrings.uiPanelConfigLovelaceDashboardsDetailDelete
        strings.addDashboard = FrontendStrings.uiPanelConfigLovelaceDashboardsPickerAddDashboard
        strings.setAsDefault = FrontendStrings.uiPanelConfigLovelaceDashboardsPickerSetAsDefault
        strings.loadFailed = FrontendStrings.uiPanelConfigLovelaceDashboardsPickerLoadFailed
        strings.panelTitles = NavigationPageStrings.appPanelTitles
        strings.confirmDeleteTitle = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigLovelaceDashboardsConfirmDeleteTitle,
            ["dashboard_title": $0]
        ) }
        strings.confirmDeleteText = FrontendStrings.uiPanelConfigLovelaceDashboardsConfirmDeleteText
        strings.duplicateTitle = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigLovelaceDashboardsDuplicateTitle,
            ["title": $0]
        ) }
        strings.duplicateFailed = FrontendStrings.uiPanelConfigLovelaceDashboardsDuplicateFailed
        strings.cantEditYAML = FrontendStrings.uiPanelConfigLovelaceDashboardsCantEditYaml
        strings.editDashboard = FrontendStrings.uiPanelLovelaceMenuConfigureUi
        strings.newDashboard = FrontendStrings.uiPanelConfigLovelaceDashboardsDetailNewDashboard
        strings.title = FrontendStrings.uiPanelConfigLovelaceDashboardsDetailTitle
        strings.icon = FrontendStrings.uiPanelConfigLovelaceDashboardsDetailIcon
        strings.url = FrontendStrings.uiPanelConfigLovelaceDashboardsDetailUrl
        strings.urlError = FrontendStrings.uiPanelConfigLovelaceDashboardsDetailUrlErrorMsg
        strings.requireAdmin = FrontendStrings.uiPanelConfigLovelaceDashboardsDetailRequireAdmin
        strings.showInSidebar = FrontendStrings.uiPanelConfigLovelaceDashboardsDetailShowSidebar
        strings.update = FrontendStrings.uiPanelConfigLovelaceDashboardsDetailUpdate
        strings.create = FrontendStrings.uiPanelConfigHelpersDialogCreate
        strings.setDefaultConfirmTitle = FrontendStrings.uiPanelConfigLovelaceDashboardsDetailSetDefaultConfirmTitle
        strings.setDefaultConfirmText = FrontendStrings.uiPanelConfigLovelaceDashboardsDetailSetDefaultConfirmText
        strings.setDefaultConfirmNote = FrontendStrings.uiPanelConfigLovelaceDashboardsDetailSetDefaultConfirmNote
        strings.setDefaultAdminOnlyTitle = FrontendStrings.uiPanelConfigLovelaceDashboardsDetailSetDefaultAdminOnlyTitle
        strings.setDefaultAdminOnlyText = FrontendStrings.uiPanelConfigLovelaceDashboardsDetailSetDefaultAdminOnlyText
        strings.editPanel = FrontendStrings.uiPanelConfigLovelaceDashboardsPanelDetailEditPanel
        strings.resetToDefault = FrontendStrings.uiPanelConfigLovelaceDashboardsPanelDetailResetToDefault
        strings.requireAdminHelper = FrontendStrings.uiPanelConfigLovelaceDashboardsPanelDetailRequireAdminHelper
        strings.newHeader = FrontendStrings.uiPanelConfigLovelaceDashboardsDialogNewHeader
        strings.createEmpty = FrontendStrings.uiPanelConfigLovelaceDashboardsDialogNewCreateEmpty
        strings.createEmptyDescription = FrontendStrings.uiPanelConfigLovelaceDashboardsDialogNewCreateEmptyDescription
        strings.newHeadingDefault = FrontendStrings.uiPanelConfigLovelaceDashboardsDialogNewHeadingDefault
        strings.searchDashboards = FrontendStrings.uiPanelConfigLovelaceDashboardsDialogNewSearchDashboards
        strings.strategyMapTitle = FrontendStrings.uiPanelLovelaceEditorCardMapName
        strings.strategyMapDescription = FrontendStrings.uiPanelConfigLovelaceDashboardsDialogNewStrategyMapDescription
        strings.strategyWebpageTitle = FrontendStrings.uiPanelConfigLovelaceDashboardsDialogNewStrategyIframeTitle
        strings.strategyWebpageDescription = FrontendStrings
            .uiPanelConfigLovelaceDashboardsDialogNewStrategyIframeDescription
        strings.strategyOverviewLegacyTitle = FrontendStrings
            .uiPanelConfigLovelaceDashboardsDialogNewStrategyOverviewLegacyTitle
        strings.strategyOverviewLegacyDescription =
            FrontendStrings.uiPanelConfigLovelaceDashboardsDialogNewStrategyOverviewLegacyDescription
        strings.webpageURL = FrontendStrings.uiPanelLovelaceEditorStrategyIframeUrl
        strings.defaultSectionTitle = FrontendStrings.uiPanelLovelaceEditorSectionDefaultSectionTitle
        strings.resourcesCaption = FrontendStrings.uiPanelConfigLovelaceResourcesCaption
        strings.resourceTypes = [
            "css": FrontendStrings.uiPanelConfigLovelaceResourcesTypesCss,
            "html": FrontendStrings.uiPanelConfigLovelaceResourcesTypesHtml,
            "js": FrontendStrings.uiPanelConfigLovelaceResourcesTypesJs,
            "module": FrontendStrings.uiPanelConfigLovelaceResourcesTypesModule,
        ]
        strings.resourcesUnavailable = FrontendStrings.uiPanelConfigLovelaceResourcesUnavailable
        strings.resourcesUnavailableSafeMode = FrontendStrings.uiPanelConfigLovelaceResourcesUnavailableSafeMode
        strings.noResources = FrontendStrings.uiPanelConfigLovelaceResourcesPickerNoResources
        strings.addResource = FrontendStrings.uiPanelConfigLovelaceResourcesPickerAddResource
        strings.resourceConfirmDeleteTitle = FrontendStrings.uiPanelConfigLovelaceResourcesConfirmDeleteTitle
        strings.resourceConfirmDeleteText = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigLovelaceResourcesConfirmDeleteText,
            ["url": $0]
        ) }
        strings.resourcesCantEditYAML = FrontendStrings.uiPanelConfigLovelaceResourcesCantEditYaml
        strings.newResource = FrontendStrings.uiPanelConfigLovelaceResourcesDetailNewResource
        strings.resourceWarningHeader = FrontendStrings.uiPanelConfigLovelaceResourcesDetailWarningHeader
        strings.resourceWarningText = FrontendStrings.uiPanelConfigLovelaceResourcesDetailWarningText
        strings.resourceURL = FrontendStrings.uiPanelConfigLovelaceDashboardsDetailUrl
        strings.resourceType = FrontendStrings.uiPanelConfigLovelaceResourcesDetailType
        strings.takeControlHeader = FrontendStrings.uiPanelLovelaceEditorSaveConfigHeader
        strings.takeControlParagraph = FrontendStrings.uiPanelLovelaceEditorSaveConfigPara
        strings.takeControlSure = FrontendStrings.uiPanelLovelaceEditorSaveConfigParaSure
        strings.takeControlYAMLMode = FrontendStrings.uiPanelLovelaceEditorSaveConfigYamlMode
        strings.takeControlYAMLControl = FrontendStrings.uiPanelLovelaceEditorSaveConfigYamlControl
        strings.takeControlEmpty = FrontendStrings.uiPanelLovelaceEditorSaveConfigEmptyConfig
        strings.takeControlSave = FrontendStrings.uiPanelConfigAutomationEditorTakeControl
        strings.takeControlFailed = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigAutomationEditorErrorsSaveFailed,
            ["problems": $0]
        ) }
        return strings
    }
}
