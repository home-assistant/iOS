import Foundation

/// Every word the pages say, in English unless the host hands translations in through
/// `\.dashboardPanelStrings`. A value with arguments is a function of them.
///
/// A class, so that a page holding it in its environment holds one reference: as a value, its
/// hundreds of words were copied into every closure of a page, which ran past the stack of a
/// device's main thread.
public final class DashboardPanelStrings {
    public var calendarAddEvent = "Add event"
    public var calendarAllDay = "All day"
    public var calendarCalendar = "Calendar"
    public var calendarCalendars = "My calendars"
    public var calendarDeleteEvent = "Delete event"
    public var calendarDeletePrompt = "Do you want to delete this event?"
    public var calendarDescription = "Description"
    public var calendarEditEvent = "Edit event"
    public var calendarEnd = "End"
    public var calendarLocation = "Location"
    public var calendarNoCalendars = "There are no calendars."
    public var calendarNoEvents = "No events"
    public var calendarRecurringDeletePrompt = "Which events do you want to delete?"
    public var calendarRecurringUpdatePrompt = "Which events do you want to update?"
    public var calendarRepeat = "Repeat"
    public var calendarRepeatCustom = "Custom"
    public var calendarRepeatDaily = "Daily"
    /// "Repeat interval: %li"
    public var calendarRepeatInterval: (Int) -> String = { String(format: "Repeat interval: %li", $0) }
    public var calendarRepeatMonthly = "Monthly"
    public var calendarRepeatNone = "No repeat"
    public var calendarRepeatWeekly = "Weekly"
    public var calendarRepeatYearly = "Yearly"
    public var calendarSave = "Save event"
    public var calendarStart = "Start"
    public var calendarSummary = "Summary"
    public var calendarTentative = "Tentative"
    public var calendarThisAndFuture = "This and all future events"
    public var calendarThisEvent = "Only this event"
    public var calendarToday = "Today"
    public var cancelLabel = "Cancel"
    public var closeLabel = "Close"
    /// The words of the pages about the home's registries.
    public var config = DashboardConfigStrings()
    public var discoveredAdd = "Add"
    public var discoveredAddDevice = "Adding a device"
    public var discoveredIgnore = "Ignore"
    public var discoveredNone = "No devices were discovered"
    public var discoveredOpenConfigurationUrl = "Open device page"
    public var discoveredTitle = "Discovered"
    /// What the home draws now.
    public var energyBadgePower = "Power usage"
    public var energyBadgeGasFlow = "Gas flow rate"
    public var energyBadgeWaterFlow = "Water flow rate"
    /// "Total energy exported: %@"
    public var energyBalanceExported: (String) -> String = { String(format: "Total energy exported: %@", $0) }
    /// "Total energy imported: %@"
    public var energyBalanceImported: (String) -> String = { String(format: "Total energy imported: %@", $0) }
    /// "Net energy exported: %@"
    public var energyBalanceNetExport: (String) -> String = { String(format: "Net energy exported: %@", $0) }
    /// "Net energy imported: %@"
    public var energyBalanceNetImport: (String) -> String = { String(format: "Net energy imported: %@", $0) }
    public var energyBattery = "Battery"
    public var energyCardDevicesDetail = "Individual devices detail"
    public var energyCardEnergyFlow = "Energy flow"
    public var energyCardGasConsumption = "Gas consumption"
    public var energyCardGasFlow = "Gas flow"
    public var energyCardGasFlowNow = "Current gas flow"
    public var energyCardGridBalance = "Grid energy balance"
    public var energyCardPowerFlow = "Current power flow"
    public var energyCardPowerProfile = "Power profile"
    public var energyCardSolarProduction = "Solar production"
    public var energyCardWaterConsumption = "Water consumption"
    public var energyCardWaterFlow = "Water flow"
    public var energyCardWaterFlowNow = "Current water flow"
    /// "You are comparing the period %@ with the period %@"
    public var energyCompareInfo: (String, String) -> String = { String(
        format: "You are comparing the period %@ with the period %@",
        $0,
        $1
    ) }
    public var energyDateCombineSources = "Combine sources"
    public var energyDateCompare = "Compare data"
    public var energyDateDownloadData = "Download data"
    public var energyDateLast12Months = "Last 12 months"
    public var energyDateLast365Days = "Last 365 days"
    public var energyDateMoreOptions = "More options"
    public var energyDateNext = "Next"
    public var energyDateNow = "Now"
    public var energyDatePrevious = "Previous"
    public var energyDateSelectPeriod = "Select time period"
    public var energyDateThisQuarter = "This quarter"
    public var energyDevices = "Individual devices"
    public var energyDistribution = "Energy distribution"
    public var energyFailed = "The energy statistics could not be read."
    public var energyGas = "Gas"
    public var energyGaugeEntityNotFound = "Entity not found"
    public var energyGaugeLowCarbonConsumed = "Low-carbon electricity consumed"
    public var energyGaugeLowCarbonNotCalculated = "Consumed low-carbon electricity couldn't be calculated"
    public var energyGaugeLowCarbonTooltip =
        "This card indicates how much of the electricity consumed by your home was generated using non-fossil fuels like solar, wind, and nuclear. The higher, the better!"
    public var energyGaugeNetConsumedGrid = "Net imported from the grid"
    public var energyGaugeNetReturnedGrid = "Net exported to the grid"
    public var energyGaugeNeutralityColors =
        "If the needle is in the purple, you exported more energy to the grid than you imported from it. If it's in the blue, you imported more energy from the grid than you exported."
    public var energyGaugeNeutralityNotCalculated = "Grid neutrality could not be calculated"
    public var energyGaugeNeutralityTooltip = "This card indicates your grid energy usage."
    public var energyGaugeNotProducedSolar = "You have not produced any solar energy"
    public var energyGaugeSelfConsumedSolar = "Self-consumed solar energy"
    public var energyGaugeSelfSufficiency = "Self-sufficiency"
    public var energyGaugeSelfSufficiencyNotCalculated = "Self-sufficiency couldn't be calculated"
    public var energyGaugeSelfSufficiencyTooltip =
        "This card indicates how much of the electricity consumed by your home came from on-site sources (such as solar panels or batteries)."
    public var energyGaugeSolarConsumedBatteryTooltip =
        "If this number is typically very low, indicating excess solar production, you might want to consider charging a home battery or electric car from your solar panels at times of high solar production."
    public var energyGaugeSolarConsumedNotCalculated = "Self-consumed solar energy couldn't be calculated"
    public var energyGaugeSolarConsumedTooltip =
        "This card indicates how much of the solar energy you produced was used by your home instead of being exported to the grid."
    public var energyGraphChangeChartType = "Change chart type"
    /// The line of what the home used in the power profile.
    public var energyGraphConsumption = "Consumption"
    /// "Net grid cost %@"
    public var energyGraphNetCost: (String) -> String = { String(format: "Net grid cost %@", $0) }
    public var energyGraphNoData =
        "There is no data to show. It can take up to 2 hours for new data to arrive after you configure your energy dashboard."
    public var energyGraphNoDataPeriod = "There is no data for this period."
    /// The devices of a flow diagram that use too little to be drawn one by one.
    public var energyGraphOther = "Other"
    /// "Production %@"
    public var energyGraphProduction: (String) -> String = { String(format: "Production %@", $0) }
    /// "Total %@"
    public var energyGraphTotal: (String) -> String = { String(format: "Total %@", $0) }
    /// "Total produced %@"
    public var energyGraphTotalProduced: (String) -> String = { String(format: "Total produced %@", $0) }
    public var energyGrid = "Grid"
    public var energyHome = "Home"
    public var energyNotSetUp = "The energy dashboard has not been set up yet. Setting it up has no native version yet."
    public var energyPhraseBatteryTotal = "Battery total"
    public var energyPhraseGasTotal = "Gas total"
    public var energyPhraseGridTotal = "Grid total"
    public var energyPhraseLowCarbon = "Low-carbon"
    /// "%@ charged"
    public var energyPhraseNamedBatteryCharged: (String) -> String = { String(format: "%@ charged", $0) }
    /// "%@ discharged"
    public var energyPhraseNamedBatteryDischarged: (String) -> String = { String(format: "%@ discharged", $0) }
    /// "%@ consumed"
    public var energyPhraseNamedGridConsumed: (String) -> String = { String(format: "%@ consumed", $0) }
    /// "%@ exported"
    public var energyPhraseNamedGridExported: (String) -> String = { String(format: "%@ exported", $0) }
    /// "%@ imported"
    public var energyPhraseNamedGridImported: (String) -> String = { String(format: "%@ imported", $0) }
    public var energyPhraseOverReportedConsumption = "Over-reported consumption"
    public var energyPhraseSolarTotal = "Solar total"
    public var energyPhraseTotalCosts = "Total costs"
    /// "%@ (untracked)"
    public var energyPhraseUntracked: (String) -> String = { String(format: "%@ (untracked)", $0) }
    public var energyPhraseUntrackedConsumption = "Untracked consumption"
    public var energyPhraseWaterTotal = "Water total"
    public var energySolar = "Solar"
    public var energyTableCost = "Cost"
    public var energyTableEnergy = "Energy"
    public var energyTablePreviousCost = "Previous cost"
    public var energyTablePreviousEnergy = "Previous energy"
    public var energyTableSource = "Source"
    public var energyTotal = "Total"
    public var energyTotals = "Totals"
    public var energyUsage = "Electricity"
    public var energyViewElectricity = "Electricity"
    public var energyViewGas = "Gas"
    public var energyViewNow = "Now"
    public var energyViewSummary = "Summary"
    public var energyViewWater = "Water"
    public var energyWater = "Water"
    public var errorLabel = "Error"
    public var historyChangeSources = "Change sources"
    public var historyClearFilter = "Clear filter"
    public var historyFailed = "The history could not be read."
    public var historyNoResults =
        "No history for the current selection. Try changing the targets, filters, or time range."
    public var historyNoResultsTitle = "No results found"
    public var historyNoTargets = "No targets selected"
    public var historyRangeLast12Hours = "Last 12 hours"
    public var historyRangeLast24Hours = "Last 24 hours"
    public var historyRangeLast30Days = "Last 30 days"
    public var historyRangeLast7Days = "Last 7 days"
    public var historyRangeLastHour = "Last hour"
    public var historyRangeSelect = "Select"
    public var historyRangeThisMonth = "This month"
    public var historyRangeThisWeek = "This week"
    public var historyRangeThisYear = "This year"
    public var historyRangeTimeFrom = "Time from"
    public var historyRangeTimeTo = "Time to"
    public var historyRangeToday = "Today"
    public var historyRangeYesterday = "Yesterday"
    /// "Show %li results"
    public var historyShowResults: (Int) -> String = { String(format: "Show %li results", $0) }
    public var historySources = "Sources"
    /// "Sources: %li"
    public var historySourcesCount: (Int) -> String = { String(format: "Sources: %li", $0) }
    public var historyStartSearch = "Select areas, devices, entities or labels to see their history"
    public var historyStartSearchTitle = "Nothing to show yet"
    public var historyTargetAdd = "Add target"
    public var historyTargetAreas = "Areas"
    public var historyTargetDevices = "Devices"
    public var historyTargetEntities = "Entities"
    /// "%li entities"
    public var historyTargetEntitiesCount: (Int) -> String = { String(format: "%li entities", $0) }
    public var historyTargetLabels = "Labels"
    public var historyTargetNoTargets = "No targets"
    public var historyTargetRemove = "Remove"
    public var logbookFailed = "The logbook could not be read."
    public var logbookNoResults =
        "No activity for the current selection. Try changing the targets, filters, or time range."
    public var logbookNoTargets = "Showing all activity. Add targets to narrow it down."
    public var mapActivity = "Activity"
    public var mapActivityUnavailable = "Activity couldn't be loaded"
    public var mapBack = "Back"
    public var mapDevices = "Devices"
    public var mapDirections = "Directions"
    public var mapMe = "Me"
    public var mapNoActivity = "No recent activity"
    public var mapNoOneHere = "No one here"
    public var mapOnePerson = "1 person"
    public var mapPeople = "People"
    /// "%li people"
    public var mapPeopleCount: (Int) -> String = { String(format: "%li people", $0) }
    public var mapResetFocus = "Reset focus"
    public var mapSettings = "Settings"
    public var mapShowList = "People, devices and zones"
    public var mapShowMore = "Show more"
    public var mapZones = "Zones"
    public var mediaBrowserChoosePlayer = "Choose player"
    public var mediaBrowserError = "Media browsing error"
    public var mediaBrowserNoItems = "No items"
    /// "Hidden because the selected player can't play them: %li"
    public var mediaBrowserNotShown: (Int) -> String = { String(
        format: "Hidden because the selected player can't play them: %li",
        $0
    ) }
    public var mediaBrowserNothingPlaying = "Nothing playing"
    public var mediaBrowserPlay = "Play"
    public var mediaBrowserRetry = "Try again"
    public var mediaBrowserThisDevice = "This device"
    public var okLabel = "OK"
    public var profileAccessTokensConfirmDeleteText: (String) -> String = { String(
        format: "Are you sure you want to delete the long-lived access token for %@?",
        $0
    ) }
    public var profileAccessTokensConfirmDeleteTitle = "Delete long-lived access token?"
    public var profileAccessTokensCreate = "Create token"
    /// "Created %@"
    public var profileAccessTokensCreated: (String) -> String = { String(format: "Created %@", $0) }
    /// "Token created: %@"
    public var profileAccessTokensCreatedTitle: (String) -> String = { String(format: "Token created: %@", $0) }
    public var profileAccessTokensCreateFailed = "Failed to create the access token."
    public var profileAccessTokensDeleteFailed = "Failed to delete the access token."
    public var profileAccessTokensDescription = """
    Create long-lived access tokens to allow your scripts to interact with your Home Assistant instance. \
    Each token will be valid for 10 years from creation. The following long-lived access tokens are \
    currently active.
    """
    public var profileAccessTokensEmpty = "You have no long-lived access tokens yet."
    public var profileAccessTokensGenerateQRCode = "Generate QR code"
    public var profileAccessTokensHeader = "Long-lived access tokens"
    public var profileAccessTokensLearnMore = "Learn how to make authenticated requests."
    public var profileAccessTokensName = "Name"
    public var profileAccessTokensNameExists = "A token with this name already exists."
    public var profileAccessTokensPromptCopy = "Copy your access token. It will not be shown again."
    public var profileAccentColor = "Accent color"
    public var profileChangePassword = "Change password"
    public var profileChangePasswordConfirm = "Confirm new password"
    public var profileChangePasswordCurrent = "Current password"
    public var profileChangePasswordDeleteFailed = "Not all devices could be logged out"
    public var profileChangePasswordLogOutAll = "Do you want to log out from all devices?"
    public var profileChangePasswordLogOutAllText = """
    This will require you to log in again on all devices with your new password, including this one.
    """
    public var profileChangePasswordMismatch = "Entered new password values do not match"
    public var profileChangePasswordNew = "New password"
    public var profileChangePasswordNewIsOld = "New password must be different than current password"
    public var profileChangePasswordSubmit = "Submit"
    public var profileChangePasswordSuccess = "Password changed successfully"
    public var profileCopied = "Copied to clipboard"
    public var profileCopy = "Copy"
    /// "You are currently logged in as %@."
    public var profileCustomizeSidebar = "Change the order and hide items from the sidebar"
    public var profileDashboard = "Dashboard"
    public var profileDashboardClimate = "Climate"
    public var profileDashboardDescription = "Pick a default dashboard to show."
    public var profileDashboardEnergy = "Energy"
    public var profileDashboardHome = "Home"
    public var profileDashboardLight = "Lights"
    public var profileDashboardLovelace = "Overview"
    public var profileDashboardMaintenance = "Maintenance"
    public var profileDashboardSecurity = "Security"
    public var profileDashboardSystem = "Auto (use system settings)"
    public var profileDateFormat = "Date format"
    public var profileDateFormatDescription = "Choose how dates are formatted."
    public var profileDateFormatDMY = "Day-Month-Year"
    public var profileDateFormatMDY = "Month-Day-Year"
    public var profileDateFormatYMD = "Year-Month-Day"
    public var profileDelete = "Delete"
    public var profileDeleteAll = "Delete all"
    public var profileDisable = "Disable"
    public var profileEdit = "Edit"
    /// `ui.panel.profile.edit_profile.title`, and the button that opens it.
    public var profileEditProfile = "Edit profile"
    public var profileEditName = "Name"
    public var profileEditNameHelper = "This name is also used for the person linked to your user."
    public var profileEditNameHelperReadOnly = """
    Your person is configured in YAML, so only your user name is changed.
    """
    public var profileEditNameRequired = "Name is required"
    public var profileEditNoPerson = """
    Your user is not linked to a person, so you cannot add a picture. Ask an administrator to link \
    your user to a person.
    """
    public var profileEditPictureReadOnly = """
    Your person is configured in YAML, so its picture cannot be changed here.
    """
    public var profileEntityIdPicker = "Display entity IDs in picker"
    public var profileEntityIdPickerDescription = "Shows the full entity IDs when selecting entities from a menu list."
    public var profileFirstWeekday = "First day of the week"
    public var profileFirstWeekdayDescription = "Choose the starting day for calendars."
    public var profileFormatLanguage = "Auto (use language setting)"
    public var profileFormatSystem = "Use system locale"
    public var profileHelpTranslating = "Help translating"
    public var profileIsOwner = "You are an owner."
    public var profileLanguage = "Language"
    public var profileLocalization = "Localization"
    public var profileLocalizationDescription = "Language, time zone, date, time, and number formats"
    public var profileLocalizationDetail = """
    These settings are tied to your account and control how dates, times, and numbers are displayed.
    """
    public var profileLogOut = "Log out"
    public var profileLogOutText = "Are you sure you want to log out?"
    public var profileLogOutTitle = "Log out?"
    /// "Are you sure you want to disable %@?"
    public var profileMFAConfirmDisable: (String) -> String = { String(
        format: "Are you sure you want to disable %@?",
        $0
    ) }
    public var profileMFAEnable = "Enable"
    public var profileMFAHeader = "Multi-factor authentication modules"
    public var profileNo = "No"
    public var profileNumberFormat = "Number format"
    public var profileNumberFormatDescription = "Choose how numbers are formatted."
    public var profileNumberFormatNone = "None"
    public var profilePrimaryColor = "Primary color"
    public var profileSecurity = "Security"
    public var profileSecurityDescription = "Password, multi-factor authentication, and access tokens"
    public var profileSessionsAndroidApp = "Android app"
    /// "The refresh token for '%@' will never expire. …"
    public var profileSessionsConfirmDisableExpirationText: (String) -> String = { String(
        format: """
        The refresh token for '%@' will never expire. Disabling token expiration can reduce security. \
        Only disable token expiration on devices that are infrequently used (+90 days between use).
        """,
        $0
    ) }
    public var profileSessionsConfirmDisableExpirationTitle = "Disable token expiration?"
    public var profileSessionsConfirmDeleteAll = """
    Are you sure you want to delete all refresh tokens? These associated devices will not have access \
    anymore. Your current session and long-lived access tokens will not be deleted.
    """
    public var profileSessionsConfirmDeleteAllTitle = "Delete all refresh tokens?"
    /// "The refresh token for '%@' will be permanently deleted. …"
    public var profileSessionsConfirmDeleteText: (String) -> String = { String(
        format: """
        The refresh token for '%@' will be permanently deleted. This associated device will not have \
        access anymore.
        """,
        $0
    ) }
    public var profileSessionsConfirmDeleteTitle = "Delete refresh token?"
    /// "Created %@"
    public var profileSessionsCreated: (String) -> String = { String(format: "Created %@", $0) }
    public var profileSessionsCurrent = "Your current session"
    public var profileSessionsDeleteAll = "Delete all tokens"
    public var profileSessionsDeleteFailed = "Failed to delete the refresh token."
    public var profileSessionsDescription = """
    Each refresh token represents a login session. Refresh tokens will be automatically deleted when you \
    log out. Unused refresh tokens will be automatically deleted after 90 days. The following refresh \
    tokens are currently active for your account.
    """
    public var profileSessionsDisableExpiration = "Disable token expiration"
    public var profileSessionsDisableExpirationFailed = "Failed to disable refresh token expiration"
    public var profileSessionsEnableExpiration = "Enable token expiration"
    public var profileSessionsEnableExpirationFailed = "Failed to enable refresh token expiration"
    /// "Expires %@"
    public var profileSessionsExpires: (String) -> String = { String(format: "Expires %@", $0) }
    public var profileSessionsHeader = "Refresh tokens"
    public var profileSessionsIOSApp = "iOS app"
    /// "Last used %@ from %@"
    public var profileSessionsLastUsed: (String, String) -> String = { String(
        format: "Last used %@ from %@",
        $0,
        $1
    ) }
    public var profileSessionsNeverExpires = "Never expires"
    public var profileSessionsNotUsed = "Has never been used"
    public var profileTheme = "Theme"
    public var profileThemeAuto = "Auto"
    public var profileThemeCustomColors = "Custom colors"
    public var profileThemeDark = "Dark"
    /// ""%@" has fixed colors and doesn't switch between light and dark mode."
    public var profileThemeFixedColors: (String) -> String = { String(
        format: "\"%@\" has fixed colors and doesn't switch between light and dark mode.",
        $0
    ) }
    public var profileThemeLearnMore = "Learn about themes"
    public var profileThemeLight = "Light"
    public var profileThemeMode = "Theme mode"
    public var profileThemeNoThemes = "No themes available."
    /// ""%@" only has a dark mode."
    public var profileThemeOnlyDark: (String) -> String = { String(format: "\"%@\" only has a dark mode.", $0) }
    /// ""%@" only has a light mode."
    public var profileThemeOnlyLight: (String) -> String = { String(format: "\"%@\" only has a light mode.", $0) }
    public var profileThemeReset = "Reset colors"
    public var profileThemeSaveFailed = "Unable to save theme settings to your user profile."
    /// "The accent color is set by "%@"."
    public var profileThemeSetsAccentColor: (String) -> String = { String(
        format: "The accent color is set by \"%@\".",
        $0
    ) }
    /// "Both colors are set by "%@"."
    public var profileThemeSetsBothColors: (String) -> String = { String(
        format: "Both colors are set by \"%@\".",
        $0
    ) }
    /// "The primary color is set by "%@"."
    public var profileThemeSetsPrimaryColor: (String) -> String = { String(
        format: "The primary color is set by \"%@\".",
        $0
    ) }
    public var profileThemeUseDefault = "Use default theme"
    public var profileTimeFormat = "Time format"
    public var profileTimeFormat12 = "12 hours (AM/PM)"
    public var profileTimeFormat24 = "24 hours"
    public var profileTimeFormatDescription = "Choose how times are formatted."
    public var profileTimeZone = "Time zone"
    public var profileTimeZoneDescription = "Choose the time zone to use for displaying times."
    /// "Use your local time zone (%@)"
    public var profileTimeZoneLocal: (String) -> String = { String(format: "Use your local time zone (%@)", $0) }
    /// "Use server time zone (%@)"
    public var profileTimeZoneServer: (String) -> String = { String(format: "Use server time zone (%@)", $0) }
    public var profileUserPreferences = "Appearance"
    public var profileUserPreferencesDescription = "Default dashboard and sidebar"
    public var profileUserPreferencesDetail = """
    The following settings are tied to your account and will persist across all sessions and devices.
    """
    public var profileYes = "Yes"
    /// "This stops working in version %@. Please address before upgrading."
    public var repairsBreaksInVersion: (String) -> String = { String(
        format: "This stops working in version %@. Please address before upgrading.",
        $0
    ) }
    /// "%@ by %@"
    public var repairsCreatedAtBy: (String, String) -> String = { String(format: "%@ by %@", $0, $1) }
    public var repairsCritical = "Critical"
    public var repairsError = "Error"
    public var repairsFailed = "The repairs could not be loaded."
    public var repairsIgnore = "Ignore"
    /// "This issue was ignored in version %@."
    public var repairsIgnoredInVersion: (String) -> String = { String(
        format: "This issue was ignored in version %@.",
        $0
    ) }
    /// "Ignored in version %@"
    public var repairsIgnoredInVersionShort: (String) -> String = { String(format: "Ignored in version %@", $0) }
    public var repairsLearnMore = "Learn more"
    public var repairsNoRepairs = "There are currently no repairs pending"
    public var repairsRepair = "Repair"
    /// "Reported by %@"
    public var repairsReportedBy: (String) -> String = { String(format: "Reported by %@", $0) }
    public var repairsShowIgnored = "Show ignored repairs"
    public var repairsTitle = "Repairs"
    public var repairsUnignore = "Unignore"
    public var todoActive = "Active"
    public var todoAddItem = "Add item"
    public var todoClearConfirmMessage = "The completed items will be permanently removed from the to-do list."
    public var todoClearConfirmTitle = "Remove completed items?"
    public var todoClearItems = "Remove completed items"
    public var todoCompleted = "Completed"
    public var todoDeleteConfirm = "Do you want to delete this item?"
    public var todoDeleteItem = "Delete item"
    public var todoDescription = "Description"
    public var todoDue = "Due date"
    public var todoEditItem = "Edit item"
    public var todoNoItems = "You have no to-do items!"
    public var todoNoLists = "There are no to-do lists."
    public var todoSave = "Save item"
    public var todoSummary = "Task name"
    public var todoToday = "Today"
    public var unavailablePageMessage = "This page has no native version yet."
    public var updatesCheck = "Check for updates"
    public var updatesGroupApps = "Apps"
    public var updatesGroupSystem = "Home Assistant"
    public var updatesInstalling = "Installing"
    public var updatesNoArea = "No area"
    public var updatesNoNewUpdates = "No new updates found"
    public var updatesNoUpdateEntitiesMessage = "You do not have any integrations that provide updates."
    public var updatesNoUpdateEntitiesTitle = "Unable to check for updates"
    public var updatesNoUpdates = "No updates available"
    public var updatesNotInstallableTitle = "Not installable"
    public var updatesNotLoadedMessage = "The integrations that provide updates are not loaded. Try again later."
    public var updatesShowSkipped = "Show skipped updates"
    public var updatesSkipped = "Skipped"
    public var updatesSkippedTitle = "Skipped updates"
    public var updatesTitle = "Updates"
    public var updatesUpdate = "Update"
    public var updatesUpdateAll = "Update all"
    /// The words of the system's pages, the dashboards' and voice assistants' settings and the
    /// developer tools.
    public var system = DashboardSystemStrings()
    /// The words of the pages that run data entry flows.
    public var flow = DashboardFlowStrings()
    /// The words about the server's startup: its details, and what is said while it starts.
    public var startup = DashboardStartupStrings()

    public init() {}
}
