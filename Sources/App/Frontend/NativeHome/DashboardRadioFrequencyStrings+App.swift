import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Integrations.RadioFrequency

extension DashboardRadioFrequencyStrings {
    /// The radio frequency panel's words in the user's language, from the app's translations.
    static var app: DashboardRadioFrequencyStrings {
        var strings = DashboardRadioFrequencyStrings()
        strings.title = Words.title
        strings.statusOnline = Words.statusOnline
        strings.statusOffline = Words.statusOffline
        strings.devicesOnlineSummary = { Words.devicesOnlineSummary($0, $1) }
        strings.devicesCount = { $0 == 1 ? Words.DevicesCount.one($0) : Words.DevicesCount.other($0) }
        strings.noDevices = Words.noDevices
        strings.loadingError = Words.loadingError
        strings.name = Words.name
        strings.type = Words.type
        strings.frequencies = Words.frequencies
        strings.lastUsed = Words.lastUsed
        strings.devicesNavigation = Words.devicesNavigation
        return strings
    }
}
