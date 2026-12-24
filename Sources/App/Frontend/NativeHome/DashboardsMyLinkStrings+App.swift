import HADashboardPanelsKit
import Shared

extension DashboardsMyLinkStrings {
    /// What a My Home Assistant link that leads nowhere is answered with in the user's language, from the app's
    /// translations.
    static var app: DashboardsMyLinkStrings {
        var strings = DashboardsMyLinkStrings()
        strings.notSupported = L10n.NativeHome.Dashboards.MyLinks.notSupported
        strings.componentNotLoaded = { L10n.NativeHome.Dashboards.MyLinks.componentNotLoaded($0) }
        strings.noSupervisor = L10n.NativeHome.Dashboards.MyLinks.noSupervisor
        strings.notApp = L10n.NativeHome.Dashboards.MyLinks.notApp
        strings.urlError = L10n.NativeHome.Dashboards.MyLinks.urlError
        strings.error = L10n.NativeHome.Dashboards.MyLinks.error
        strings.faqLink = L10n.NativeHome.Dashboards.MyLinks.faqLink
        return strings
    }
}
