import HADashboardPanelsKit
import Shared

extension HomeEditingStrings {
    /// The words of the editors around the home dashboard in the user's language, from the app's
    /// translations. The palette's colours are called as the labels' editor calls them.
    static func app(colorName: @escaping @Sendable (RegistriesThemeColor) -> String) -> HomeEditingStrings {
        let strings = HomeEditingStrings()
        strings.cancel = L10n.cancelLabel
        strings.save = L10n.saveLabel
        strings.edit = L10n.editLabel
        strings.delete = L10n.delete
        strings.failedToLoad = L10n.NativeHome.HomeEditing.failedToLoad
        strings.editorTitle = FrontendStrings.uiPanelHomeEditorTitle
        strings.editorDescription = FrontendStrings.uiPanelHomeEditorDescription
        strings.areasHint = { FrontendStrings.format(FrontendStrings.uiPanelHomeEditorAreasHint, ["areas_page": $0]) }
        strings.areasPage = FrontendStrings.uiPanelHomeEditorAreasPage
        strings.personalize = FrontendStrings.uiPanelHomeEditorPersonalize
        strings.personalizeDescription = FrontendStrings.uiPanelHomeEditorPersonalizeDescription
        strings.welcomeMessage = FrontendStrings.uiPanelHomeEditorWelcomeMessage
        strings.welcomeMessageHelper = FrontendStrings.uiPanelHomeEditorWelcomeMessageHelper
        strings.addFavoriteEntity = FrontendStrings.uiPanelLovelaceEditorStrategyHomeAddFavoriteEntity
        strings.suggestedEntities = FrontendStrings.uiPanelHomeEditorSuggestedEntities
        strings.suggestedEntitiesDescription = FrontendStrings.uiPanelHomeEditorSuggestedEntitiesDescription
        strings.suggestedEntitiesDisabledDescription = FrontendStrings
            .uiPanelHomeEditorSuggestedEntitiesDisabledDescription
        strings.summaries = FrontendStrings.uiPanelHomeEditorSummaries
        strings.summariesDescription = FrontendStrings.uiPanelHomeEditorSummariesDescription
        strings.addCustomShortcut = FrontendStrings.uiPanelHomeEditorAddCustomShortcut
        strings.saveFailed = FrontendStrings.uiPanelHomeEditorSaveFailed
        strings.securityEditorTitle = FrontendStrings.uiPanelSecurityEditorTitle
        strings.favoriteEntities = FrontendStrings.uiPanelLovelaceEditorStrategyHomeFavoriteEntities
        strings.securityFavoriteEntitiesDescription = FrontendStrings.uiPanelSecurityEditorFavoriteEntitiesDescription
        strings.securityActiveAlertEntities = FrontendStrings.uiPanelSecurityEditorActiveAlertEntities
        strings.securityActiveAlertEntitiesDescription = FrontendStrings
            .uiPanelSecurityEditorActiveAlertEntitiesDescription
        strings.securityAddAlertEntity = FrontendStrings.uiPanelSecurityEditorAddAlertEntity
        strings.securityActiveAlertEntitiesHome = FrontendStrings.uiPanelSecurityEditorActiveAlertEntitiesHome
        strings.securitySeverityLabel = FrontendStrings.uiPanelSecurityEditorSeverityLabel
        strings.securitySeverityAlert = FrontendStrings.uiPanelSecurityEditorSeverityAlert
        strings.securitySeverityWarning = FrontendStrings.uiPanelSecurityEditorSeverityWarning
        strings.securitySeverityAlertDescription = FrontendStrings.uiPanelSecurityEditorSeverityAlertDescription
        strings.securitySeverityWarningDescription = FrontendStrings.uiPanelSecurityEditorSeverityWarningDescription
        strings.securityLoadFailed = FrontendStrings.uiPanelSecurityEditorLoadFailed
        strings.securitySaveFailed = FrontendStrings.uiPanelSecurityEditorSaveFailed
        strings.editShortcut = FrontendStrings.uiPanelHomeEditorEditShortcut
        strings.shortcutPath = FrontendStrings.uiPanelHomeEditorShortcutPath
        strings.shortcutLabel = FrontendStrings.uiPanelHomeEditorShortcutLabel
        strings.shortcutIcon = FrontendStrings.uiPanelHomeEditorShortcutIcon
        strings.shortcutColor = FrontendStrings.uiPanelHomeEditorShortcutColor
        strings.bannerMessage = FrontendStrings.uiPanelHomeBannerWelcomeMessage
        strings.bannerLearnMore = FrontendStrings.uiPanelHomeBannerLearnMore
        strings.newOverviewTitle = FrontendStrings.uiPanelHomeNewOverviewDialogTitle
        strings.newOverviewDescription = FrontendStrings.uiPanelHomeNewOverviewDialogDescription
        strings.newOverviewWhatsNew = FrontendStrings.uiPanelHomeNewOverviewDialogWhatsNew
        strings.newOverviewAutomaticOrganization = FrontendStrings.uiPanelHomeNewOverviewDialogAutomaticOrganization
        strings.newOverviewAutomaticOrganizationDescription = FrontendStrings
            .uiPanelHomeNewOverviewDialogAutomaticOrganizationDescription
        strings.newOverviewFavorites = FrontendStrings.uiPanelHomeNewOverviewDialogFavorites
        strings.newOverviewFavoritesDescription = FrontendStrings.uiPanelHomeNewOverviewDialogFavoritesDescription
        strings.newOverviewExistingDashboards = FrontendStrings.uiPanelHomeNewOverviewDialogExistingDashboards
        strings
            .newOverviewExistingDashboardsDescription = {
                FrontendStrings.format(
                    FrontendStrings.uiPanelHomeNewOverviewDialogExistingDashboardsDescription,
                    ["dashboard_settings": $0]
                )
            }
        strings.newOverviewDashboardSettings = FrontendStrings.uiPanelHomeNewOverviewDialogDashboardSettings
        strings.newOverviewUnderstood = FrontendStrings.uiPanelHomeNewOverviewDialogOkUnderstood
        strings.summaryNames = [
            HomeShortcutSummaryKey.light.rawValue: FrontendStrings.uiPanelLovelaceStrategyLightLights,
            HomeShortcutSummaryKey.climate.rawValue: FrontendStrings.uiPanelLovelaceStrategyAreasGroupsClimate,
            HomeShortcutSummaryKey.security.rawValue: FrontendStrings.uiPanelLovelaceStrategyAreasGroupsSecurity,
            HomeShortcutSummaryKey.mediaPlayers.rawValue: FrontendStrings
                .uiPanelLovelaceStrategyHomeSummaryListMediaPlayers,
            HomeShortcutSummaryKey.maintenance.rawValue: FrontendStrings
                .uiPanelLovelaceStrategyHomeSummaryListMaintenance,
            HomeShortcutSummaryKey.weather.rawValue: FrontendStrings.uiPanelLovelaceStrategyHomeSummaryListWeather,
            HomeShortcutSummaryKey.energy.rawValue: FrontendStrings.uiPanelLovelaceStrategyHomeSummaryListEnergy,
        ]
        strings.colorNames = Dictionary(
            uniqueKeysWithValues: RegistriesThemeColor.palette.map { ($0.rawValue, colorName($0)) }
        )
        return strings
    }
}
