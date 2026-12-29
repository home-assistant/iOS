import HADashboardPanelsKit
import Shared

extension DashboardsMyLinkStrings {
    /// What a My Home Assistant link that leads nowhere is answered with in the user's language, from the app's
    /// translations.
    static var app: DashboardsMyLinkStrings {
        var strings = DashboardsMyLinkStrings()
        strings.notSupported = FrontendStrings.format(
            FrontendStrings.uiPanelMyNotSupported,
            ["link": FrontendStrings.uiPanelMyFaqLink]
        )
        strings.componentNotLoaded = { FrontendStrings.format(
            FrontendStrings.uiPanelMyComponentNotLoaded,
            ["integration": $0]
        ) }
        strings.noSupervisor = FrontendStrings.format(
            FrontendStrings.uiPanelMyNoSupervisor,
            ["docs_link": FrontendStrings.uiPanelMyDocumentation]
        )
        strings.notApp = FrontendStrings.format(
            FrontendStrings.uiPanelMyNotApp,
            ["link": FrontendStrings.uiPanelMyDownloadApp]
        )
        strings.urlError = FrontendStrings.uiPanelMyUrlError
        strings.error = FrontendStrings.uiPanelMyError
        strings.faqLink = FrontendStrings.uiPanelMyFaqLink
        return strings
    }
}
