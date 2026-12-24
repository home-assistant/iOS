import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Integrations.Infrared

extension DashboardInfraredStrings {
    /// The infrared panel's words in the user's language, from the app's translations.
    static var app: DashboardInfraredStrings {
        var strings = DashboardInfraredStrings()
        strings.title = Words.title
        strings.statusOnline = Words.statusOnline
        strings.statusWarning = Words.statusWarning
        strings.statusOffline = Words.statusOffline
        strings.devicesOnlineSummary = { Words.devicesOnlineSummary($0, $1) }
        strings.myDevices = Words.myDevices
        strings.devicesCount = { $0 == 1 ? Words.DevicesCount.one($0) : Words.DevicesCount.other($0) }
        strings.devicesNavigation = Words.devicesNavigation
        strings.name = Words.name
        strings.type = Words.type
        strings.lastUsed = Words.lastUsed
        strings.noDevices = Words.noDevices
        return strings
    }
}
