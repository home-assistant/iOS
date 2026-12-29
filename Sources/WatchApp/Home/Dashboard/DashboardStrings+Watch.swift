import Shared

extension DashboardStrings {
    /// The dashboards' own words in the user's language: only those the watch shows, because each one is
    /// also in the watch app's own `Localizable.strings`. The rest stay in English, and are never seen.
    static var app: DashboardStrings {
        var strings = DashboardStrings()
        strings.confirmAction = { FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceCardsActionsActionConfirmation,
            ["action": $0]
        ) }
        strings.entityNotFound = FrontendStrings.uiCardCommonEntityNotFound
        strings.areaNotFound = FrontendStrings.uiComponentsTargetPickerAreaNotFound
        strings.run = FrontendStrings.uiCardServiceRun
        strings.turnOn = L10n.Component.StateToggle.turnOn
        strings.turnOff = L10n.Component.StateToggle.turnOff
        strings.startingMessage = FrontendStrings.uiPanelLovelaceCardsStartingDescription
        strings.recoveryModeHeader = FrontendStrings.uiPanelLovelaceCardsRecoveryModeHeader
        strings.recoveryModeDescription = FrontendStrings.uiPanelLovelaceCardsRecoveryModeDescription
        strings.summaryText = { DashboardHomeSummaryText.text(for: $0) }
        strings.home = .app
        return strings
    }
}
