import Shared

extension DashboardStrings {
    /// The dashboards' own words in the user's language: only those the watch shows, because each one is
    /// also in the watch app's own `Localizable.strings`. The rest stay in English, and are never seen.
    static var app: DashboardStrings {
        var strings = DashboardStrings()
        strings.confirmAction = { L10n.NativeHome.Confirmation.action($0) }
        strings.entityNotFound = L10n.NativeHome.entityNotFound
        strings.areaNotFound = L10n.NativeHome.Area.notFound
        strings.run = L10n.NativeHome.MoreInfo.run
        strings.turnOn = L10n.Component.StateToggle.turnOn
        strings.turnOff = L10n.Component.StateToggle.turnOff
        strings.startingMessage = L10n.NativeHome.Starting.message
        strings.recoveryModeHeader = L10n.NativeHome.RecoveryMode.header
        strings.recoveryModeDescription = L10n.NativeHome.RecoveryMode.description
        strings.summaryText = { DashboardHomeSummaryText.text(for: $0) }
        strings.home = .app
        return strings
    }
}
