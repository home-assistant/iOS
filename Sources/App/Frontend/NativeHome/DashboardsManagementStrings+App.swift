import HADashboardPanelsKit
import Shared

extension DashboardsManagementStrings {
    /// The dashboards' and their resources' pages' words in the user's language, from the app's translations.
    static var app: DashboardsManagementStrings {
        var strings = DashboardsManagementStrings()
        strings.caption = L10n.NativeHome.Dashboards.Management.caption
        strings.builtIn = L10n.NativeHome.Dashboards.Management.builtIn
        strings.userCreated = L10n.NativeHome.Dashboards.Management.userCreated
        strings.defaultBadge = L10n.NativeHome.Dashboards.Management.defaultBadge
        strings.defaultDashboard = L10n.NativeHome.Dashboards.Management.defaultDashboard
        strings.yaml = L10n.NativeHome.Dashboards.Management.yaml
        strings.adminOnly = L10n.NativeHome.Dashboards.Management.adminOnly
        strings.inSidebar = L10n.NativeHome.Dashboards.Management.inSidebar
        strings.open = L10n.NativeHome.Dashboards.Management.open
        strings.edit = L10n.NativeHome.Dashboards.Management.edit
        strings.duplicate = L10n.NativeHome.Dashboards.Management.duplicate
        strings.delete = L10n.NativeHome.Dashboards.Management.delete
        strings.addDashboard = L10n.NativeHome.Dashboards.Management.addDashboard
        strings.setAsDefault = L10n.NativeHome.Dashboards.Management.setAsDefault
        strings.loadFailed = L10n.NativeHome.Dashboards.Management.loadFailed
        strings.panelTitles = [
            "home": L10n.NativeHome.Dashboards.Management.PanelTitles.home,
            "light": L10n.NativeHome.Dashboards.Management.PanelTitles.light,
            "security": L10n.NativeHome.Dashboards.Management.PanelTitles.security,
            "climate": L10n.NativeHome.Dashboards.Management.PanelTitles.climate,
            "energy": L10n.NativeHome.Dashboards.Management.PanelTitles.energy,
            "maintenance": L10n.NativeHome.Dashboards.Management.PanelTitles.maintenance,
            "map": L10n.NativeHome.Dashboards.Management.PanelTitles.map,
            "logbook": L10n.NativeHome.Dashboards.Management.PanelTitles.logbook,
            "history": L10n.NativeHome.Dashboards.Management.PanelTitles.history,
            "todo": L10n.NativeHome.Dashboards.Management.PanelTitles.todo,
            "calendar": L10n.NativeHome.Dashboards.Management.PanelTitles.calendar,
            "media-browser": L10n.NativeHome.Dashboards.Management.PanelTitles.mediaBrowser,
            "config": L10n.NativeHome.Dashboards.Management.PanelTitles.config,
            "profile": L10n.NativeHome.Dashboards.Management.PanelTitles.profile,
            "lovelace": L10n.NativeHome.Dashboards.Management.PanelTitles.lovelace,
        ]
        strings.confirmDeleteTitle = { L10n.NativeHome.Dashboards.Management.confirmDeleteTitle($0) }
        strings.confirmDeleteText = L10n.NativeHome.Dashboards.Management.confirmDeleteText
        strings.duplicateTitle = { L10n.NativeHome.Dashboards.Management.duplicateTitle($0) }
        strings.duplicateFailed = L10n.NativeHome.Dashboards.Management.duplicateFailed
        strings.cantEditYAML = L10n.NativeHome.Dashboards.Management.cantEditYaml
        strings.editDashboard = L10n.NativeHome.Dashboards.Management.editDashboard
        strings.newDashboard = L10n.NativeHome.Dashboards.Management.newDashboard
        strings.title = L10n.NativeHome.Dashboards.Management.title
        strings.icon = L10n.NativeHome.Dashboards.Management.icon
        strings.url = L10n.NativeHome.Dashboards.Management.url
        strings.urlError = L10n.NativeHome.Dashboards.Management.urlError
        strings.requireAdmin = L10n.NativeHome.Dashboards.Management.requireAdmin
        strings.showInSidebar = L10n.NativeHome.Dashboards.Management.showInSidebar
        strings.update = L10n.NativeHome.Dashboards.Management.update
        strings.create = L10n.NativeHome.Dashboards.Management.create
        strings.setDefaultConfirmTitle = L10n.NativeHome.Dashboards.Management.setDefaultConfirmTitle
        strings.setDefaultConfirmText = L10n.NativeHome.Dashboards.Management.setDefaultConfirmText
        strings.setDefaultConfirmNote = L10n.NativeHome.Dashboards.Management.setDefaultConfirmNote
        strings.setDefaultAdminOnlyTitle = L10n.NativeHome.Dashboards.Management.setDefaultAdminOnlyTitle
        strings.setDefaultAdminOnlyText = L10n.NativeHome.Dashboards.Management.setDefaultAdminOnlyText
        strings.editPanel = L10n.NativeHome.Dashboards.Management.editPanel
        strings.resetToDefault = L10n.NativeHome.Dashboards.Management.resetToDefault
        strings.requireAdminHelper = L10n.NativeHome.Dashboards.Management.requireAdminHelper
        strings.newHeader = L10n.NativeHome.Dashboards.Management.newHeader
        strings.createEmpty = L10n.NativeHome.Dashboards.Management.createEmpty
        strings.createEmptyDescription = L10n.NativeHome.Dashboards.Management.createEmptyDescription
        strings.newHeadingDefault = L10n.NativeHome.Dashboards.Management.newHeadingDefault
        strings.searchDashboards = L10n.NativeHome.Dashboards.Management.searchDashboards
        strings.strategyMapTitle = L10n.NativeHome.Dashboards.Management.strategyMapTitle
        strings.strategyMapDescription = L10n.NativeHome.Dashboards.Management.strategyMapDescription
        strings.strategyWebpageTitle = L10n.NativeHome.Dashboards.Management.strategyWebpageTitle
        strings.strategyWebpageDescription = L10n.NativeHome.Dashboards.Management.strategyWebpageDescription
        strings.strategyOverviewLegacyTitle = L10n.NativeHome.Dashboards.Management.strategyOverviewLegacyTitle
        strings.strategyOverviewLegacyDescription =
            L10n.NativeHome.Dashboards.Management.strategyOverviewLegacyDescription
        strings.webpageURL = L10n.NativeHome.Dashboards.Management.webpageUrl
        strings.defaultSectionTitle = L10n.NativeHome.Dashboards.Management.defaultSectionTitle
        strings.resourcesCaption = L10n.NativeHome.Dashboards.Management.resourcesCaption
        strings.resourceTypes = [
            "css": L10n.NativeHome.Dashboards.Management.ResourceTypes.css,
            "html": L10n.NativeHome.Dashboards.Management.ResourceTypes.html,
            "js": L10n.NativeHome.Dashboards.Management.ResourceTypes.js,
            "module": L10n.NativeHome.Dashboards.Management.ResourceTypes.module,
        ]
        strings.resourcesUnavailable = L10n.NativeHome.Dashboards.Management.resourcesUnavailable
        strings.resourcesUnavailableSafeMode = L10n.NativeHome.Dashboards.Management.resourcesUnavailableSafeMode
        strings.noResources = L10n.NativeHome.Dashboards.Management.noResources
        strings.addResource = L10n.NativeHome.Dashboards.Management.addResource
        strings.resourceConfirmDeleteTitle = L10n.NativeHome.Dashboards.Management.resourceConfirmDeleteTitle
        strings.resourceConfirmDeleteText = { L10n.NativeHome.Dashboards.Management.resourceConfirmDeleteText($0) }
        strings.resourcesCantEditYAML = L10n.NativeHome.Dashboards.Management.resourcesCantEditYaml
        strings.newResource = L10n.NativeHome.Dashboards.Management.newResource
        strings.resourceWarningHeader = L10n.NativeHome.Dashboards.Management.resourceWarningHeader
        strings.resourceWarningText = L10n.NativeHome.Dashboards.Management.resourceWarningText
        strings.resourceURL = L10n.NativeHome.Dashboards.Management.resourceUrl
        strings.resourceType = L10n.NativeHome.Dashboards.Management.resourceType
        strings.takeControlHeader = L10n.NativeHome.Dashboards.Management.takeControlHeader
        strings.takeControlParagraph = L10n.NativeHome.Dashboards.Management.takeControlParagraph
        strings.takeControlSure = L10n.NativeHome.Dashboards.Management.takeControlSure
        strings.takeControlYAMLMode = L10n.NativeHome.Dashboards.Management.takeControlYamlMode
        strings.takeControlYAMLControl = L10n.NativeHome.Dashboards.Management.takeControlYamlControl
        strings.takeControlEmpty = L10n.NativeHome.Dashboards.Management.takeControlEmpty
        strings.takeControlSave = L10n.NativeHome.Dashboards.Management.takeControlSave
        strings.takeControlFailed = { L10n.NativeHome.Dashboards.Management.takeControlFailed($0) }
        return strings
    }
}
