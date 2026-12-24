import HADashboardPanelsKit
import Shared

extension DashboardsProfileStrings {
    /// The sidebar's editor's and the multi-factor authentication set-up's words in the user's language, from the app's
    /// translations.
    static var app: DashboardsProfileStrings {
        var strings = DashboardsProfileStrings()
        strings.editSidebar = L10n.NativeHome.Dashboards.Profile.editSidebar
        strings.editSubtitle = L10n.NativeHome.Dashboards.Profile.editSubtitle
        strings.defaultSuffix = L10n.NativeHome.Dashboards.Profile.defaultSuffix
        strings.resetToDefaults = L10n.NativeHome.Dashboards.Profile.resetToDefaults
        strings.resetConfirmation = L10n.NativeHome.Dashboards.Profile.resetConfirmation
        strings.hidden = L10n.NativeHome.Dashboards.Profile.hidden
        strings.hide = { L10n.NativeHome.Dashboards.Profile.hide($0) }
        strings.show = { L10n.NativeHome.Dashboards.Profile.show($0) }
        strings.mfaTitleAborted = L10n.NativeHome.Dashboards.Profile.mfaTitleAborted
        strings.mfaTitleSuccess = L10n.NativeHome.Dashboards.Profile.mfaTitleSuccess
        strings.mfaStepDone = { L10n.NativeHome.Dashboards.Profile.mfaStepDone($0) }
        strings.mfaSubmit = L10n.NativeHome.Dashboards.Profile.mfaSubmit
        strings.mfaUnknownError = L10n.NativeHome.Dashboards.Profile.mfaUnknownError
        return strings
    }
}
