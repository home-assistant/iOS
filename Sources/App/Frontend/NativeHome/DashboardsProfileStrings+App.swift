import HADashboardPanelsKit
import Shared

extension DashboardsProfileStrings {
    /// The sidebar's editor's and the multi-factor authentication set-up's words in the user's language, from the app's
    /// translations.
    static var app: DashboardsProfileStrings {
        var strings = DashboardsProfileStrings()
        strings.editSidebar = FrontendStrings.uiSidebarEditSidebar
        strings.editSubtitle = FrontendStrings.uiSidebarEditSubtitle
        strings.defaultSuffix = FrontendStrings.uiSidebarDefault
        strings.resetToDefaults = FrontendStrings.uiPanelConfigAppsConfigurationResetDefaults
        strings.resetConfirmation = FrontendStrings.uiSidebarResetConfirmation
        strings.hidden = FrontendStrings.uiPanelConfigEntitiesPickerStatusHidden
        strings.hide = { FrontendStrings.format(FrontendStrings.uiComponentsItemsDisplayEditorHide, ["label": $0]) }
        strings.show = { FrontendStrings.format(FrontendStrings.uiComponentsItemsDisplayEditorShow, ["label": $0]) }
        strings.mfaTitleAborted = FrontendStrings.uiPanelProfileMfaSetupTitleAborted
        strings.mfaTitleSuccess = FrontendStrings.uiPanelProfileMfaSetupTitleSuccess
        strings.mfaStepDone = { FrontendStrings.format(FrontendStrings.uiPanelProfileMfaSetupStepDone, ["step": $0]) }
        strings.mfaSubmit = FrontendStrings.uiPanelProfileMfaSetupSubmit
        strings.mfaUnknownError = L10n.NativeHome.Dashboards.Profile.mfaUnknownError
        return strings
    }
}
