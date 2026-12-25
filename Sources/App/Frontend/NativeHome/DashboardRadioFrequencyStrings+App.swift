import HADashboardPanelsKit
import Shared

extension DashboardRadioFrequencyStrings {
    /// The radio frequency panel's words in the user's language, from the app's translations.
    static var app: DashboardRadioFrequencyStrings {
        var strings = DashboardRadioFrequencyStrings()
        strings.title = FrontendStrings.uiPanelConfigRadioFrequencyTitle
        strings.statusOnline = FrontendStrings.uiPanelConfigRadioFrequencyStatusOnline
        strings.statusOffline = FrontendStrings.uiPanelConfigRadioFrequencyStatusOffline
        strings.devicesOnlineSummary = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigRadioFrequencyDevicesOnlineSummary,
            ["online": $0, "total": $1]
        ) }
        strings.devicesCount = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigRadioFrequencyDevicesCount,
            ["count": $0]
        ) }
        strings.noDevices = FrontendStrings.uiPanelConfigRadioFrequencyNoDevices
        strings.loadingError = FrontendStrings.uiPanelConfigRadioFrequencyLoadingError
        strings.name = FrontendStrings.uiPanelConfigRadioFrequencyName
        strings.type = FrontendStrings.uiPanelConfigRadioFrequencyType
        strings.frequencies = FrontendStrings.uiPanelConfigRadioFrequencyFrequencies
        strings.lastUsed = FrontendStrings.uiPanelConfigRadioFrequencyLastUsed
        strings.devicesNavigation = FrontendStrings.uiPanelConfigRadioFrequencyDevicesNavigation
        return strings
    }
}
