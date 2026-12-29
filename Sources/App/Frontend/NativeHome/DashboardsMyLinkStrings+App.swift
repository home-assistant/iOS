import HADashboardPanelsKit
import Shared

extension DashboardsMyLinkStrings {
    /// What a My Home Assistant link that leads nowhere is answered with in the user's language, from the app's
    /// translations.
    static var app: DashboardsMyLinkStrings {
        var strings = DashboardsMyLinkStrings()
        strings.notSupported = L10n.NativeHome.Dashboards.MyLinks.notSupported
        strings.componentNotLoaded = { FrontendStrings.format(
            FrontendStrings.uiPanelMyComponentNotLoaded,
            ["integration": $0]
        ) }
        strings.noSupervisor = L10n.NativeHome.Dashboards.MyLinks.noSupervisor
        strings.notApp = L10n.NativeHome.Dashboards.MyLinks.notApp
        strings.urlError = FrontendStrings.uiPanelMyUrlError
        strings.error = FrontendStrings.uiPanelMyError
        strings.faqLink = FrontendStrings.uiPanelMyFaqLink
        return strings
    }
}
