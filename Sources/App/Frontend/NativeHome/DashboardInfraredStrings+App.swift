import HADashboardPanelsKit
import Shared

extension DashboardInfraredStrings {
    /// The infrared panel's words in the user's language, from the app's translations.
    static var app: DashboardInfraredStrings {
        var strings = DashboardInfraredStrings()
        strings.title = FrontendStrings.uiPanelConfigInfraredTitle
        strings.statusOnline = FrontendStrings.uiPanelConfigInfraredStatusOnline
        strings.statusWarning = FrontendStrings.uiPanelConfigInfraredStatusWarning
        strings.statusOffline = FrontendStrings.uiPanelConfigInfraredStatusOffline
        strings.devicesOnlineSummary = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigInfraredDevicesOnlineSummary,
            ["online": $0, "total": $1]
        ) }
        strings.myDevices = FrontendStrings.uiPanelConfigInfraredMyDevices
        strings
            .devicesCount = { FrontendStrings.format(FrontendStrings.uiPanelConfigInfraredDevicesCount, ["count": $0]) }
        strings.devicesNavigation = FrontendStrings.uiPanelConfigInfraredDevicesNavigation
        strings.name = FrontendStrings.uiPanelConfigInfraredName
        strings.type = FrontendStrings.uiPanelConfigInfraredType
        strings.lastUsed = FrontendStrings.uiPanelConfigInfraredLastUsed
        strings.noDevices = FrontendStrings.uiPanelConfigInfraredNoDevices
        return strings
    }
}
