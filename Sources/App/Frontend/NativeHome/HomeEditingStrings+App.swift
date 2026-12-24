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
        strings.editorTitle = L10n.NativeHome.HomeEditing.Editor.title
        strings.editorDescription = L10n.NativeHome.HomeEditing.Editor.description
        strings.areasHint = { L10n.NativeHome.HomeEditing.Editor.areasHint($0) }
        strings.areasPage = L10n.NativeHome.HomeEditing.Editor.areasPage
        strings.personalize = L10n.NativeHome.HomeEditing.Editor.personalize
        strings.personalizeDescription = L10n.NativeHome.HomeEditing.Editor.personalizeDescription
        strings.welcomeMessage = L10n.NativeHome.HomeEditing.Editor.welcomeMessage
        strings.welcomeMessageHelper = L10n.NativeHome.HomeEditing.Editor.welcomeMessageHelper
        strings.addFavoriteEntity = L10n.NativeHome.HomeEditing.Editor.addFavoriteEntity
        strings.suggestedEntities = L10n.NativeHome.HomeEditing.Editor.suggestedEntities
        strings.suggestedEntitiesDescription = L10n.NativeHome.HomeEditing.Editor.suggestedEntitiesDescription
        strings.suggestedEntitiesDisabledDescription = L10n.NativeHome.HomeEditing.Editor
            .suggestedEntitiesDisabledDescription
        strings.summaries = L10n.NativeHome.HomeEditing.Editor.summaries
        strings.summariesDescription = L10n.NativeHome.HomeEditing.Editor.summariesDescription
        strings.addCustomShortcut = L10n.NativeHome.HomeEditing.Editor.addCustomShortcut
        strings.saveFailed = L10n.NativeHome.HomeEditing.Editor.saveFailed
        strings.securityEditorTitle = L10n.NativeHome.HomeEditing.Security.title
        strings.favoriteEntities = L10n.NativeHome.HomeEditing.Security.favoriteEntities
        strings.securityFavoriteEntitiesDescription = L10n.NativeHome.HomeEditing.Security.favoriteEntitiesDescription
        strings.securityActiveAlertEntities = L10n.NativeHome.HomeEditing.Security.activeAlertEntities
        strings.securityActiveAlertEntitiesDescription = L10n.NativeHome.HomeEditing.Security
            .activeAlertEntitiesDescription
        strings.securityAddAlertEntity = L10n.NativeHome.HomeEditing.Security.addAlertEntity
        strings.securityActiveAlertEntitiesHome = L10n.NativeHome.HomeEditing.Security.activeAlertEntitiesHome
        strings.securitySeverityLabel = L10n.NativeHome.HomeEditing.Security.Severity.label
        strings.securitySeverityAlert = L10n.NativeHome.HomeEditing.Security.Severity.alert
        strings.securitySeverityWarning = L10n.NativeHome.HomeEditing.Security.Severity.warning
        strings.securitySeverityAlertDescription = L10n.NativeHome.HomeEditing.Security.Severity.alertDescription
        strings.securitySeverityWarningDescription = L10n.NativeHome.HomeEditing.Security.Severity.warningDescription
        strings.securityLoadFailed = L10n.NativeHome.HomeEditing.Security.loadFailed
        strings.securitySaveFailed = L10n.NativeHome.HomeEditing.Security.saveFailed
        strings.editShortcut = L10n.NativeHome.HomeEditing.Shortcut.edit
        strings.shortcutPath = L10n.NativeHome.HomeEditing.Shortcut.path
        strings.shortcutLabel = L10n.NativeHome.HomeEditing.Shortcut.label
        strings.shortcutIcon = L10n.NativeHome.HomeEditing.Shortcut.icon
        strings.shortcutColor = L10n.NativeHome.HomeEditing.Shortcut.color
        strings.bannerMessage = L10n.NativeHome.HomeEditing.Banner.welcomeMessage
        strings.bannerLearnMore = L10n.NativeHome.HomeEditing.Banner.learnMore
        strings.newOverviewTitle = L10n.NativeHome.HomeEditing.NewOverview.title
        strings.newOverviewDescription = L10n.NativeHome.HomeEditing.NewOverview.description
        strings.newOverviewWhatsNew = L10n.NativeHome.HomeEditing.NewOverview.whatsNew
        strings.newOverviewAutomaticOrganization = L10n.NativeHome.HomeEditing.NewOverview.automaticOrganization
        strings.newOverviewAutomaticOrganizationDescription = L10n.NativeHome.HomeEditing.NewOverview
            .automaticOrganizationDescription
        strings.newOverviewFavorites = L10n.NativeHome.HomeEditing.NewOverview.favorites
        strings.newOverviewFavoritesDescription = L10n.NativeHome.HomeEditing.NewOverview.favoritesDescription
        strings.newOverviewExistingDashboards = L10n.NativeHome.HomeEditing.NewOverview.existingDashboards
        strings
            .newOverviewExistingDashboardsDescription = {
                L10n.NativeHome.HomeEditing.NewOverview.existingDashboardsDescription($0)
            }
        strings.newOverviewDashboardSettings = L10n.NativeHome.HomeEditing.NewOverview.dashboardSettings
        strings.newOverviewUnderstood = L10n.NativeHome.HomeEditing.NewOverview.okUnderstood
        strings.summaryNames = [
            HomeShortcutSummaryKey.light.rawValue: L10n.NativeHome.Summary.lights,
            HomeShortcutSummaryKey.climate.rawValue: L10n.NativeHome.Summary.climate,
            HomeShortcutSummaryKey.security.rawValue: L10n.NativeHome.Summary.security,
            HomeShortcutSummaryKey.mediaPlayers.rawValue: L10n.NativeHome.Summary.mediaPlayers,
            HomeShortcutSummaryKey.maintenance.rawValue: L10n.NativeHome.Summary.maintenance,
            HomeShortcutSummaryKey.weather.rawValue: L10n.NativeHome.Summary.weather,
            HomeShortcutSummaryKey.energy.rawValue: L10n.NativeHome.Summary.energy,
        ]
        strings.colorNames = Dictionary(
            uniqueKeysWithValues: RegistriesThemeColor.palette.map { ($0.rawValue, colorName($0)) }
        )
        return strings
    }
}
