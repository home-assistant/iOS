import HADashboardUIKit

/// The words of the settings' pages about the home's registries (areas, devices, entities,
/// integrations, automations, scenes, scripts, helpers, labels, categories, tags, people, zones
/// and users), as the frontend says them in English (`ui.panel.config.*`). A value with arguments
/// is a function of them; a count picks its plural itself.
public struct DashboardConfigStrings {
    // MARK: Common

    public var loadFailed = "The page could not be loaded."
    public var search = "Search"
    public var noResults = "No matching results"
    /// "%li device" / "%li devices"
    public var countDevices: (Int) -> String = { $0 == 1 ? "1 device" : "\($0) devices" }
    /// "%li service" / "%li services"
    public var countServices: (Int) -> String = { $0 == 1 ? "1 service" : "\($0) services" }
    /// "%li entity" / "%li entities"
    public var countEntities: (Int) -> String = { $0 == 1 ? "1 entity" : "\($0) entities" }

    // MARK: Areas

    public var areasTitle = "Areas"
    public var areasOtherAreas = "Other areas"
    public var areasNoAreas = "Looks like you have no areas yet!"
    public var areaNotFound = "Area not found."
    public var areaEntities = "Entities"
    public var areaNoEntities = "There are no entities directly linked to this area."
    public var areaAssigned = "Assigned to this area"
    public var areaTargeting = "Targeting this area"
    public var devicesTitle = "Devices"
    public var devicesNone = "No devices"
    /// `unnamed_device` of a device.
    public var unnamedDevice = "Unnamed device"
    public var automationsHeading = "Automations"
    public var automationsNone = "No automations"
    public var scenesHeading = "Scenes"
    public var scenesNone = "No scenes"
    public var scriptsHeading = "Scripts"
    public var scriptsNone = "No scripts"

    // MARK: Tables

    public var filters = "Filters"
    public var status = "Status"
    /// "Group by %@"
    public var groupBy: (String) -> String = { "Group by \($0)" }
    public var sortBy: (String) -> String = { "Sort by \($0)" }
    public var dontGroup = "Don't group"
    public var ungrouped = "Ungrouped"
    public var columnArea = "Area"
    public var columnIntegration = "Integration"
    public var columnManufacturer = "Manufacturer"
    public var columnDevice = "Device"
    public var columnDomain = "Domain"
    public var columnAvailability = "Availability"
    public var columnVisibility = "Visibility"
    public var statusDisabled = "Disabled"
    public var statusEnabled = "Enabled"
    public var statusHidden = "Hidden"
    public var statusUnavailable = "Unavailable"
    public var statusReadOnly = "Unmanageable"
    public var statusNotProvided = "Not provided"

    // MARK: Devices

    /// "Search %li device" / "Search %li devices"
    public var devicesSearch: (Int) -> String = { $0 == 1 ? "Search 1 device" : "Search \($0) devices" }
    /// "Part of %@"
    public var devicePartOf: (String) -> String = { "Part of \($0)" }
    public var deviceNotFound = "Device / service not found."
    public var deviceInfoHeading = "Device info"
    public var serviceInfoHeading = "Service info"
    /// "by %@"
    public var deviceManufacturer: (String) -> String = { "by \($0)" }
    public var devicePartOfLabel = "Part of"
    public var deviceConnectedVia = "Connected via"
    /// "Firmware: %@"
    public var deviceFirmware: (String) -> String = { "Firmware: \($0)" }
    /// "Version %@"
    public var deviceVersion: (String) -> String = { "Version \($0)" }
    /// "Hardware: %@"
    public var deviceHardware: (String) -> String = { "Hardware: \($0)" }
    /// "Serial number: %@"
    public var deviceSerialNumber: (String) -> String = { "Serial number: \($0)" }
    public var deviceVisit = "Visit"
    public var deviceConnectedDevices = "Connected devices"
    public var deviceChildDevices = "Child devices"
    /// `enabled_cause`: "The device is disabled by user", with what disabled it.
    public var deviceDisabledBy: (_ isService: Bool, _ cause: RegistryDisabler) -> String = { isService, cause in
        let type = isService ? "service" : "device"
        let by = switch cause {
        case .user: "user"
        case .integration: "integration"
        case .configEntry: "config entry"
        case .device: "parent device"
        case .hass, .unknown: "Home Assistant"
        }
        return "The \(type) is disabled by \(by)"
    }

    public var entitiesControl = "Controls"
    public var entitiesSensor = "Sensors"
    public var entitiesNotify = "Notifiers"
    public var entitiesEvent = "Events"
    public var entitiesAssist = "Assist"
    public var entitiesConfig = "Configuration"
    public var entitiesDiagnostic = "Diagnostic"
    public var entitiesNone = "This device has no entities"
    /// "+%li disabled entity" / "+%li disabled entities"
    public var entitiesDisabled: (Int) -> String = { $0 == 1 ? "+1 disabled entity" : "+\($0) disabled entities" }
    public var entitiesShowLess = "Show less"
    public var entityHidden = "Hidden"

    // MARK: Entities

    public var entitiesTitle = "Entities"
    /// "Search %li entity" / "Search %li entities"
    public var entitiesSearch: (Int) -> String = { $0 == 1 ? "Search 1 entity" : "Search \($0) entities" }
    public var entitiesNoEntities = "No entities"
    public var statusAvailable = "Available"
    public var statusVisible = "Visible"

    // MARK: Integrations

    public var integrationsTitle = "Integrations"
    public var integrationsSearch = "Search integrations"
    public var integrationsNone = "Nothing configured yet"
    public var integrationsNoneFound = "No integrations found"
    public var integrationsConfigured = "Configured"
    public var integrationsDiscovered = "Discovered"
    public var integrationsIgnored = "Ignored"
    public var integrationsDisabled = "Disabled"
    public var integrationsShowIgnored = "Show ignored integrations"
    public var integrationsShowDisabled = "Show disabled integrations"
    public var integrationsNoDevicesOrEntities = "No devices or entities"
    public var integrationEntries = "Integration entries"
    public var integrationNoEntries = "No entries"
    public var integrationYAMLEntry = """
    This integration was not set up via the UI; you have either set it up in YAML, or it is a dependency set up by \
    another integration. If you want to configure it, you will need to do so in your configuration.yaml file.
    """
    /// "%li entry" / "%li entries"
    public var countEntries: (Int) -> String = { $0 == 1 ? "1 entry" : "\($0) entries" }
    /// `config_entry.state`: what an entry's state is called.
    public var entryState: (ConfigEntryState) -> String = { state in
        switch state {
        case .loaded: "Loaded"
        case .setupError: "Failed to set up"
        case .migrationError: "Migration error"
        case .setupRetry: "Failed setup, will retry"
        case .notLoaded: "Not loaded"
        case .failedUnload: "Failed to unload"
        case .setupInProgress: "Initializing"
        case .unloadInProgress: "Unloading"
        case .unknown: "Unknown"
        }
    }

    /// `config_entry.attention.all` and `.some`: "1 of 2 entries failed to set up, retrying".
    public var entriesAttention: (_ attention: Int, _ count: Int, _ state: ConfigEntryState?) -> String = {
        attention, count, state in
        let entries = count == 1 ? "entry" : "entries"
        let verbCount = attention >= count ? count : attention
        let what = switch state {
        case .setupError: "failed to set up"
        case .setupRetry: "failed to set up, retrying"
        case .migrationError: "failed to migrate"
        case .failedUnload: "failed to unload"
        case .notLoaded: verbCount == 1 ? "is not loaded" : "are not loaded"
        default: verbCount == 1 ? "needs attention" : "need attention"
        }
        return attention >= count ? "\(count) \(entries) \(what)" : "\(attention) of \(count) \(entries) \(what)"
    }

    // MARK: Automations, scenes and scripts

    public var automationsTitle = "Automations"
    public var scenesTitle = "Scenes"
    public var scriptsTitle = "Scripts"
    /// "Search %li automation" / "Search %li automations"
    public var automationsSearch: (Int) -> String = { $0 == 1 ? "Search 1 automation" : "Search \($0) automations" }
    /// "Search %li scene" / "Search %li scenes"
    public var scenesSearch: (Int) -> String = { $0 == 1 ? "Search 1 scene" : "Search \($0) scenes" }
    /// "Search %li script" / "Search %li scripts"
    public var scriptsSearch: (Int) -> String = { $0 == 1 ? "Search 1 script" : "Search \($0) scripts" }
    /// `automation.picker.empty_header`, `empty_text_1` and `empty_text_2` with the user's name
    public var automationsEmptyTitle = "Start automating"
    public var automationsEmptyText = "Automations make Home Assistant automatically respond to things happening in "
        + "and around your home."
    public var automationsEmptyExample: (String) -> String = { user in
        "Automations connect triggers to actions in a 'when trigger then action' fashion with optional conditions. "
            + "For example: 'When the sun sets and if \(user) is home, then turn on the lights'."
    }

    public var scenesEmptyTitle = "Create your first scene"
    public var scenesEmptyText = "Scenes capture entities' states, so you can re-experience the same scene later on. "
        + "For example, a 'Watching TV' scene that dims the living room lights, sets a warm white color and turns on "
        + "the TV."
    public var scriptsEmptyTitle = "Create your first script"
    public var scriptsEmptyText = "A script is a sequence of actions that can be run from a dashboard, an automation, "
        + "or be triggered by voice. For example, a 'Wake-up routine' script that gradually turns on the light in the "
        + "bedroom and opens the blinds after a delay."
    public var learnMore = "Learn more"
    public var lastTriggered = "Last triggered"
    public var lastActivated = "Last activated"
    public var never = "Never"
    public var runActions = "Run actions"
    public var runScript = "Run"
    public var activateScene = "Activate"
    public var automationEnabled = "Enabled"
    public var automationDisabled = "Automation is disabled"
    public var automationUnavailable = "Automation is unavailable"
    public var automationDescription = "Description"
    public var automationMode = "Mode"
    public var category = "Category"
    public var labelsTitle = "Labels"
    public var sceneEntities = "Entities"

    // MARK: Helpers

    public var helpersTitle = "Helpers"
    /// "Search %li helper" / "Search %li helpers"
    public var helpersSearch: (Int) -> String = { $0 == 1 ? "Search 1 helper" : "Search \($0) helpers" }
    public var helpersNone = "Looks like you don't have any helpers yet!"
    /// `helpers.types`: what a helper domain is called.
    public var helperType: (HelperDomain) -> String = { domain in
        switch domain {
        case .inputText: "Text"
        case .inputNumber: "Number"
        case .inputSelect: "Dropdown"
        case .inputBoolean: "Toggle"
        case .inputButton: "Button"
        case .inputDatetime: "Date and/or time"
        case .counter: "Counter"
        case .timer: "Timer"
        case .schedule: "Schedule"
        }
    }

    // MARK: Labels, categories and tags

    public var labelsNone = "You don't have any labels"
    public var categoriesTitle = "Categories"
    public var categoriesNone = "No categories"
    public var tagsTitle = "Tags"
    public var tagsNone = "No tags"
    public var tagsNeverScanned = "Never scanned"
    /// "Last scanned: %@"
    public var tagsLastScanned: (String) -> String = { "Last scanned: \($0)" }

    // MARK: People, zones and users

    public var peopleTitle = "People"
    public var peopleNone = "Looks like you have not added any people yet."
    public var peopleConfiguredInYAML = "People configured via configuration.yaml cannot be edited via the UI."
    public var zonesTitle = "Zones"
    public var zonesNone = "Looks like you have not created any zones yet."
    public var zonesConfiguredInYAML = "Zones configured via configuration.yaml cannot be edited via the UI."
    public var zonesHome = "Home Assistant location"
    public var usersTitle = "Users"
    public var usersOwner = "Owner"
    public var usersSystem = "System user"
    public var usersLocal = "Local user"
    public var usersNotActive = "Disabled"
    /// `groups`: what a user group is called.
    public var userGroup: (ConfigUserGroup) -> String = { group in
        switch group {
        case .admin: "Administrators"
        case .users: "Users"
        case .readOnly: "Read-only users"
        case .unknown: "Unknown"
        }
    }

    public init() {}
}
