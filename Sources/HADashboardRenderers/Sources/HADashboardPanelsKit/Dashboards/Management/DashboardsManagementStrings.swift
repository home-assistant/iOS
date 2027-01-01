import Foundation
import HADashboardUIKit

/// The words of the dashboards' settings (`ui.panel.config.lovelace.*`) and of taking control of a
/// dashboard (`ui.panel.lovelace.editor.save_config.*`).
public struct DashboardsManagementStrings: Sendable {
    // MARK: The list (`dashboards.*`, `dashboards.picker.*`)

    public var caption = "Dashboards"
    public var builtIn = "Built-in"
    public var userCreated = "User created"
    /// `dashboards.picker.headers.default`.
    public var defaultBadge = "Default"
    public var defaultDashboard = "This is the default dashboard"
    public var yaml = "YAML file"
    public var adminOnly = "Admin-only"
    public var inSidebar = "In sidebar"
    public var open = "Open"
    public var edit = "Edit"
    public var duplicate = "Duplicate"
    public var delete = "Delete"
    public var addDashboard = "Add dashboard"
    public var setAsDefault = "Set as default"
    public var loadFailed = "An unknown error occurred while loading dashboards."
    /// The frontend's names of the built-in dashboards' panels (`panel.*`), by the panel's address.
    public var panelTitles: [String: String] = [
        "home": "Overview", "light": "Lights", "security": "Security", "climate": "Climate", "energy": "Energy",
        "maintenance": "Maintenance", "map": "Map", "logbook": "Activity", "history": "History",
        "todo": "To-do lists", "calendar": "Calendar", "media-browser": "Media", "config": "Settings",
        "profile": "Profile", "lovelace": "Overview",
    ]
    public var confirmDeleteTitle: @Sendable (_ title: String) -> String = { "Delete \($0)?" }
    public var confirmDeleteText = "This dashboard will be permanently deleted."
    public var duplicateTitle: @Sendable (_ title: String) -> String = { "\($0) (copy)" }
    public var duplicateFailed = "This dashboard could not be duplicated."
    public var cantEditYAML =
        "Dashboards created in YAML cannot be edited from the UI. Change them in configuration.yaml."

    // MARK: A dashboard's details (`dashboards.detail.*`)

    public var editDashboard = "Edit dashboard"
    public var newDashboard = "Add new dashboard"
    public var title = "Title"
    public var icon = "Icon"
    public var url = "URL"
    public var urlError =
        "The URL should contain a - and cannot contain spaces or special characters, except for _ and -"
    public var requireAdmin = "Admin-only"
    public var showInSidebar = "Add to sidebar"
    public var update = "Update"
    public var create = "Create"
    public var setDefaultConfirmTitle = "Set as default dashboard?"
    public var setDefaultConfirmText = "This dashboard will be shown to all users when opening Home Assistant."
    public var setDefaultConfirmNote = "Users who have chosen a specific dashboard in their profile will not be "
        + "affected. They must set it back to \"Auto (use system settings)\" to use this dashboard."
    public var setDefaultAdminOnlyTitle = "Can't set as default"
    public var setDefaultAdminOnlyText =
        "This dashboard is set to admin-only. Disable this limitation before setting it as default."

    // MARK: A built-in panel's details (`dashboards.panel_detail.*`)

    public var editPanel = "Edit panel"
    public var resetToDefault = "Reset to default"
    public var requireAdminHelper = "Can't be enabled because this dashboard is set as default"

    // MARK: A new dashboard (`dashboards.dialog_new.*`)

    public var newHeader = "Add dashboard"
    public var createEmpty = "New dashboard from scratch"
    public var createEmptyDescription = "Start with an empty dashboard from scratch"
    public var newHeadingDefault = "Dashboards"
    public var searchDashboards = "Search dashboards"
    public var strategyMapTitle = "Map"
    public var strategyMapDescription = "Display people and your devices on a map"
    public var strategyWebpageTitle = "Webpage"
    public var strategyWebpageDescription = "Integrate a webpage as a dashboard"
    public var strategyOverviewLegacyTitle = "Overview (Legacy)"
    public var strategyOverviewLegacyDescription = "Gives an overview of all your entities and areas they are in"
    /// `ui.panel.lovelace.editor.strategy.iframe.url`.
    public var webpageURL = "URL"
    /// `ui.panel.lovelace.editor.section.default_section_title`.
    public var defaultSectionTitle = "New section"

    // MARK: Resources (`resources.*`)

    public var resourcesCaption = "Resources"
    public var resourceTypes: [String: String] = [
        "css": "Stylesheet", "html": "HTML (deprecated)", "js": "JavaScript file (deprecated)",
        "module": "JavaScript module",
    ]
    public var resourcesUnavailable = "Resources unavailable"
    public var resourcesUnavailableSafeMode = "Resources are not available in safe mode"
    public var noResources = "No resources"
    public var addResource = "Add resource"
    public var resourceConfirmDeleteTitle = "Delete resource?"
    public var resourceConfirmDeleteText: @Sendable (_ url: String) -> String = {
        "\($0) will be permanently deleted."
    }

    public var resourcesCantEditYAML = "Your resources are in YAML mode, therefore you cannot manage them through "
        + "the UI. Manage them in configuration.yaml."
    public var newResource = "Add new resource"
    public var resourceWarningHeader = "Be cautious!"
    public var resourceWarningText = "Adding resources can be dangerous, make sure you know the source of the "
        + "resource and trust them. Bad resources could seriously harm your system."
    public var resourceURL = "URL"
    public var resourceType = "Resource type"

    // MARK: Taking control (`ui.panel.lovelace.editor.save_config.*`)

    public var takeControlHeader = "Take control of your dashboard"
    public var takeControlParagraph = "This dashboard is currently being maintained by Home Assistant. It is "
        + "automatically updated when new entities or dashboard components become available. If you take "
        + "control, this dashboard will no longer be automatically updated. You can always create a new "
        + "dashboard in settings to play around with."
    public var takeControlSure = "Are you sure you want to take control of your user interface?"
    public var takeControlYAMLMode = "You are using YAML mode for this dashboard, which means you cannot change "
        + "your dashboard config from the UI. If you want to manage this dashboard from the UI, remove "
        + "'mode: yaml' from your dashboard configuration in 'configuration.yaml.'."
    public var takeControlYAMLControl = "To take control in YAML mode, create a YAML file with the name you "
        + "specified in your config for this dashboard, or the default 'ui-lovelace.yaml'."
    public var takeControlEmpty = "Start with an empty dashboard"
    public var takeControlSave = "Take control"
    public var takeControlFailed: @Sendable (_ message: String) -> String = { "Saving failed: \($0)" }

    public init() {}

    /// What a dashboard of the list is called: a built-in one by the frontend's word for its
    /// panel, any other by its own title.
    public func title(of dashboard: ManagedDashboard) -> String {
        if dashboard.kind == .builtIn {
            return panelTitle(dashboard.title) ?? panelTitles[dashboard.urlPath] ?? dashboard.title
                ?? dashboard.urlPath
        }
        return dashboard.title ?? dashboard.urlPath
    }

    /// The frontend's word for a built-in panel, by the title the server gives it (`media_browser`).
    func panelTitle(_ title: String?) -> String? {
        title.flatMap { NavigationPageStrings.panelTitle(for: $0, in: panelTitles) }
    }

    public func resourceTypeName(_ type: DashboardResourceType) -> String {
        resourceTypes[type.rawValue] ?? type.rawValue
    }
}
