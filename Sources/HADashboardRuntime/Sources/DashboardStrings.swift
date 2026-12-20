import Foundation

/// The words a dashboard shows that are its own, not the server's: labels of controls, and what
/// it says when something is missing.
///
/// The renderer has no translations of its own. Whoever shows a dashboard hands these over in the
/// user's language; the defaults are English, for previews and tests.
public struct DashboardStrings {
    public var ok = "OK"
    public var cancel = "Cancel"
    /// What is asked before an action whose configuration says to ask and gives no question.
    public var confirmAction: (_ action: String) -> String = { "Are you sure you want to run action “\($0)”?" }
    public var entityNotFound = "Entity not found"
    public var areaNotFound = "Area not found"
    public var details = "Details"
    public var run = "Run"
    public var press = "Press"
    // The buttons of an entity's details, and the screens they open.
    public var moreInfoSettings = "Settings"
    public var moreInfoMenu = "Menu"
    public var moreInfoAddTo = "Add to…"
    public var moreInfoDeviceInfo = "Device info"
    public var moreInfoRelated = "Related"
    public var moreInfoDetails = "Details"
    public var moreInfoServiceInfo = "Service info"
    public var moreInfoEditEntity: (_ domain: String) -> String = { domain in
        switch domain {
        case "automation": "Edit automation"
        case "script": "Edit script"
        case "scene": "Edit scene"
        case "person": "Edit person"
        default: "Edit entity"
        }
    }

    public var moreInfoEditFavorites = "Edit favorites"
    public var moreInfoResetFavorites = "Reset favorites"
    public var moreInfoCopyFavorites = "Copy favorites to..."
    public var addToAutomations = "Automations"
    public var addToScripts = "Scripts"
    public var addToAppActions = "App actions"
    public var addToNoActions = "No actions available"
    public var addToElement: (_ element: DashboardAddToElement) -> String = { element in
        switch element {
        case .automationTrigger: "Create as a new trigger"
        case .automationCondition: "Create as a new condition"
        case .automationAction, .scriptAction: "Create as a new action"
        }
    }

    public var detailsCopied = "Copied to clipboard"
    public var relatedContext = "Context"
    public var relatedFloor = "Floor"
    public var relatedArea = "Area"
    public var relatedDevice = "Device"
    public var relatedIntegration = "Integration"
    public var detailsEntity = "Entity"
    public var detailsAttributes = "Attributes"
    public var detailsEntityId = "ID"
    public var detailsState = "State"
    public var detailsLastChanged = "Last changed"
    public var detailsLastUpdated = "Last updated"
    public var detailsYAML = "Toggle YAML mode"
    public var detailsCopy = "Copies the value"
    public var detailsNone = "None"
    public var relatedEmpty = "No related items found."
    public var relatedKind: (_ kind: RelatedItemKind) -> String = { $0.title }
    public var settingsName = "Name"
    public var settingsIcon = "Icon"
    public var settingsEntityId = "Entity ID"
    public var settingsArea = "Area"
    public var settingsUseDeviceArea = "Use device area"
    public var settingsEnabled = "Enabled"
    public var settingsVisible = "Visible"
    public var settingsEnabledDescription = "Disabled entities will not be added to Home Assistant."
    public var settingsDisabledBy: (_ cause: String) -> String = { "Cannot change status. Disabled by \($0)." }
    public var settingsUpdate = "Update"
    public var settingsDelete = "Delete"
    public var settingsDeleteConfirmation: (_ name: String) -> String = {
        "Deleting \"\($0)\" is an irreversible action. Are you sure you want to continue?"
    }

    public var settingsVisibleDescription =
        "Hidden entities will not be included in auto-populated dashboards or when their area, device or label "
            + "is referenced. Their history is still tracked and you can still interact with them with actions."
    public var settingsUseDeviceAreaDescription = "You can change the device area in the device settings"
    public var settingsVoiceAssistants = "Voice assistants"
    public var settingsVoiceAssistantsDescription = "Configure aliases and expose settings for voice assistants"
    public var settingsAddLabel = "Add label"
    public var settingsRestoreName = "Restore default name"
    public var settingsMainEntity: (_ device: String) -> String = { "Main entity of the device (\($0))" }
    public var settingsMainEntityDescription = "Represents the device's main function and has no separate name."
    public var settingsType = "Type"
    public var settingsTypeDefault: (_ type: String) -> String = { "Default (\($0))" }
    public var settingsUnitOfMeasurement = "Unit of measurement"
    public var settingsPrecision = "Display precision"
    public var settingsPrecisionDefault: (_ value: String) -> String = { "Default (\($0))" }
    public var settingsRestoreEntityId = "Restore entity ID"
    public var settingsUseDeviceAreaRequired = "A main entity always uses the area of its device."
    public var settingsCopyEntityId = "Copy entity ID"
    public var settingsEntityUnavailable = "This entity is unavailable."
    public var settingsUnavailable = "This entity has no settings to change."
    public var settingsFailed = "The settings could not be saved"
    public var logbookEmpty = "No activity found."
    /// `ui.components.logbook.cause.*`: "By {name}", and the phrases before an automation's,
    /// a script's or an entity's name.
    public var logbookByUser: (_ name: String) -> String = { "By \($0)" }
    public var logbookByAutomation = "By automation: "
    public var logbookByScript = "By script: "
    public var logbookByStateChange = "By state change: "
    public var logbookScheduled = "Scheduled"
    public var logbookVia: (_ name: String) -> String = { "Via \($0)" }
    public var logbookHomeAssistantStarting = "Home Assistant starting"
    public var logbookHomeAssistantStopping = "Home Assistant stopping"
    public var logbookManualEvent = "Manual event received"
    /// `ui.components.logbook.messages.*`: what a run or a moment-in-time entity did.
    public var logbookTriggered = "Triggered"
    public var logbookRan = "Ran"
    public var logbookEventDetected = "Event detected"
    public var logbookPressed = "Pressed"
    public var logbookActivated = "Activated"
    public var logbookScanned = "Scanned"
    public var logbookUpdated = "Updated"
    public var logbookSent = "Sent"
    public var logbookDetected = "Detected"
    public var logbookTranscribed = "Transcribed"
    public var logbookSpoke = "Spoke"
    public var logbookResponded = "Responded"
    public var logbookCommandSent = "Command sent"
    /// `ui.dialogs.logbook_detail.*`.
    public var logbookDetailsTitle = "Activity details"
    public var logbookDetailsState = "State"
    public var logbookDetailsEvent = "Event"
    public var logbookDetailsTime = "Time"
    public var logbookDetailsWhatHappened = "What happened"
    public var logbookDetailsNoCause = "No cause was recorded for this activity."
    public var logbookDetailsFailed = "Could not load activity"
    /// `ui.dialogs.more_info_control.person.create_zone`.
    public var createZone = "Create zone"
    /// `ui.components.history_charts.no_history_found`.
    public var historyEmpty = "No state history found."
    public var history = "History"
    public var activity = "Activity"
    public var showMore = "Show more"
    public var historyAggregate = "5-minute aggregated"

    // What stands in for something with no native version.
    public var cardNotAvailable = "Card not available"
    public var cardNotAvailableMessage: (_ type: String) -> String = { "The \"\($0)\" card has no native version yet." }
    public var rowNotAvailable = "Row not available"
    public var featureNotAvailable: (_ type: String) -> String = { "The \"\($0)\" feature has no native version yet." }

    // Cards that stand in for the whole dashboard.
    public var startingMessage = "Home Assistant is starting, please wait…"
    public var recoveryModeHeader = "Recovery mode activated"
    public var recoveryModeDescription = "Home Assistant is running in recovery mode."

    // Controls.
    public var coverOpen = "Open"
    public var coverStop = "Stop"
    public var coverClose = "Close"
    // What a cover's buttons do, for assistive technologies.
    public var coverOpenLabel = "Open cover"
    public var coverStopLabel = "Stop cover"
    public var coverCloseLabel = "Close cover"
    public var coverOpenTiltLabel = "Open cover tilt"
    public var coverCloseTiltLabel = "Close cover tilt"
    public var coverPosition = "Position"
    public var coverTiltPosition = "Tilt position"
    // What a cover's details say while it is dragged or on its way.
    public var coverRequested: (_ value: String) -> String = { "Requested \($0)" }
    public var coverRequestedOpen = "Requested open"
    public var coverRequestedClosed = "Requested closed"
    public var coverCurrently: (_ value: String) -> String = { "Currently \($0)" }
    public var coverCurrentlyUnknown = "Currently unknown"
    public var coverOpensOnRelease = "Opens on release"
    public var coverClosesOnRelease = "Closes on release"
    public var coverSetPosition: (_ value: String) -> String = { "Set position to \($0)" }
    public var coverSetTiltPosition: (_ value: String) -> String = { "Set tilt position to \($0)" }
    public var mode = "Mode"
    public var fanMode = "Fan mode"
    public var preset = "Preset"
    public var humidifierState = "State"
    public var source = "Source"
    public var effect = "Effect"
    public var currentTemperature = "Current temperature"
    public var currentHumidity = "Current humidity"
    public var lawnMowerStart = "Start mowing"
    public var lawnMowerPause = "Pause"
    public var lawnMowerStop = "Stop"
    public var lawnMowerDock = "Return to dock"
    public var vacuumStart = "Start"
    public var vacuumPause = "Pause"
    public var vacuumStop = "Stop"
    public var vacuumLocate = "Locate"
    public var vacuumCleanSpot = "Clean spot"
    public var automationLastTriggered = "Last triggered"
    public var automationTrigger = "Run actions"
    public var counterIncrement = "Increment"
    public var counterDecrement = "Decrement"
    public var counterReset = "Reset"
    public var sunRising = "Rising"
    public var sunSetting = "Setting"
    public var sunElevation = "Elevation"
    public var sunAzimuth = "Azimuth"
    public var remoteActivity = "Current activity"
    public var scriptIdle = "Idle"
    public var scriptRunningSingle = "Running…"
    public var scriptRunningParallel: (_ active: Int) -> String = { "\($0) running…" }
    public var scriptRunningQueued: (_ queued: Int) -> String = { "\($0) queued" }
    public var scriptCancel = "Cancel"
    public var scriptCancelAll = "Cancel all"
    public var scriptRun = "Run"
    public var scriptRunScript = "Run script"
    public var scriptFieldsUnavailable =
        "This script asks for values before it runs. Filling them in has no native version yet."
    public var toggleEntity: (_ name: String) -> String = { "Toggle \($0)" }
    public var turnEntityOn: (_ name: String) -> String = { "Turn \($0) on" }
    public var turnEntityOff: (_ name: String) -> String = { "Turn \($0) off" }
    public var vacuumCleanAreas = "Clean areas"
    public var vacuumStartCleaningAreas = "Start cleaning"
    public var vacuumNoAreasHeader = "No areas mapped"
    public var vacuumNoAreasText = "Map your vacuum's segments to areas in your home to start cleaning by area."
    public var vacuumNoAreasTextNonAdmin = "Ask an administrator to map your vacuum's segments to areas."
    public var vacuumConfigure = "Configure"
    public var vacuumConfigureAreaMapping = "Configure area mapping"
    public var vacuumCleanAreasOrderHint = "The order in which areas are cleaned may not be supported by your vacuum."
    public var vacuumOtherAreas = "Other areas"
    public var vacuumReturnHome = "Return home"
    public var vacuumStartPause = "Start/pause"
    public var updateInstalledVersion = "Installed version"
    public var updateLatestVersion = "Latest version"
    public var updateBackup = "Create backup before updating"
    // Covers, valves and actions: the features under a tile.
    public var valveOpenLabel = "Open valve"
    public var valveCloseLabel = "Close valve"
    public var valveStopLabel = "Stop valve"
    public var coverFavoritePositions = "Cover favorite positions"
    public var coverFavoriteTiltPositions = "Cover favorite tilt positions"
    public var valveFavoritePositions = "Valve favorite positions"
    public var updateSkip = "Skip"
    public var updateInstall = "Install"
    public var updateBackupTitle = "Create backup?"
    public var updateBackupText = "This will create a backup before installing."
    public var updateBackupCreate = "Create"
    public var updateBackupNo = "No"
    public var dateSetSetDate = "Set date"
    public var dateSetPickerTitle = "Select date"
    public var dateSetToday = "Today"
    public var mediaTurnOn = "Turn on"
    public var mediaTurnOff = "Turn off"
    public var mediaPlay = "Play"
    public var mediaPause = "Pause"
    public var mediaStop = "Stop"
    public var mediaNextTrack = "Next track"
    public var mediaPreviousTrack = "Previous track"
    public var mediaShuffle = "Shuffle"
    public var mediaRepeat = "Repeat mode"
    public var mediaVolumeDown = "Volume down"
    public var mediaVolumeUp = "Volume up"
    public var mediaVolumeMute = "Mute"
    public var mediaBrowse = "Browse media"
    public var mediaJoin = "Join"
    public var mediaSoundMode = "Sound mode"
    // The features under a tile: `ui.card.*`, `ui.common.*` and `ui.card_features.*`.
    public var mediaVolume = "Volume"
    public var mediaVolumeMuteOn = "Volume mute"
    public var mediaVolumeMuteOff = "Volume unmute"
    public var lightHue = "Hue"
    public var lightSaturation = "Saturation"
    public var lightColorTemperature = "Color temperature"
    public var fanOscillate = "Oscillate"
    public var yes = "Yes"
    public var no = "No"
    public var timerStart = "Start"
    public var timerRestart = "Restart"
    public var timerPause = "Pause"
    public var timerCancel = "Cancel"
    public var timerFinish = "Finish"
    public var timerPresets = "Presets"
    /// What a preset's button does, by the duration it says.
    public var timerStartPreset: (_ duration: String) -> String = { "Start timer for \($0)" }
    public var forecastEmpty = "No forecast data available"
    /// What an `area-controls` button does to the area's entities of its kind: `isOn` turns them
    /// on or opens them, else off or closed.
    public var areaControl: (_ control: AreaControlDomain, _ isOn: Bool) -> String = { control, isOn in
        let verb = control.domain == .cover ? (isOn ? "Open" : "Close") : (isOn ? "Turn on" : "Turn off")
        return switch control {
        case .light: "\(verb) area lights"
        case .fan: "\(verb) area fans"
        case .switch: "\(verb) area switches"
        case .coverAwning: "\(verb) area awnings"
        case .coverBlind: "\(verb) area blinds"
        case .coverCurtain: "\(verb) area curtains"
        case .coverDamper: "\(verb) area dampers"
        case .coverDoor: "\(verb) area doors"
        case .coverGarage: "\(verb) garage door"
        case .coverGate: "\(verb) area gates"
        case .coverShade: "\(verb) area shades"
        case .coverShutter: "\(verb) area shutters"
        case .coverWindow: "\(verb) area windows"
        }
    }

    // A weather entity's details.
    public var weatherAirPressure = "Air pressure"
    public var weatherHumidity = "Humidity"
    public var weatherWindSpeed = "Wind speed"
    public var weatherVisibility = "Visibility"
    public var weatherForecast = "Forecast"
    public var weatherDaily = "Daily"
    public var weatherTwiceDaily = "Twice daily"
    public var weatherHourly = "Hourly"
    public var weatherDay = "Day"
    public var weatherNight = "Night"
    /// What a direction of the wind is called: its letters, in the user's language.
    public var weatherCardinalDirection: (_ direction: CardinalDirection) -> String = { $0.letters }
    /// What one of a light's favourite colours is called, by its place among them.
    public var lightFavoriteColor: (_ number: Int) -> String = { "Set favorite color \($0)" }
    public var waterHeaterTarget = "Target"
    public var fanSpeedLow = "Low"
    public var fanSpeedMedium = "Medium"
    public var fanSpeedHigh = "High"
    public var alarmEnterCode = "Enter code"
    public var alarmCode = "Code"
    // What an alarm's modes are called on the control that picks one: shorter than the names
    // of the states they lead to.
    public var alarmModeHome = "Home"
    public var alarmModeAway = "Away"
    public var alarmModeNight = "Night"
    public var alarmModeVacation = "Vacation"
    public var alarmModeCustomBypass = "Custom"
    public var alarmModeDisarmed = "Disarmed"

    /// The name of a thermostat's mode (`heat`, `heat_cool`), for the modes the app has words for.
    public var hvacModeName: (_ mode: String) -> String = { ClimateControlState.displayName(forMode: $0) }
    /// What a thermostat is doing right now (`heating`, `idle`), in words.
    public var hvacActionName: (_ action: String) -> String = { ClimateControlState.displayName(forMode: $0) }

    // The tiles that count something only an administrator acts on.
    public var repairsTitle = "Repairs"
    public var repairsCount: (_ count: Int) -> String = { $0 == 0 ? "No repairs" : "\($0) repairs" }
    public var updatesTitle = "Updates"
    public var updatesCount: (_ count: Int) -> String = { $0 == 0 ? "Up to date" : "\($0) updates" }
    public var discoveredDevicesTitle = "Devices discovered"
    public var discoveredDevicesCount: (_ count: Int)
        -> String = { $0 == 0 ? "No devices to add" : "\($0) devices to add" }

    /// A home summary's figures in words ("2 lights on"). `nil` when it has nothing to say, which
    /// leaves the tile with its name alone.
    public var summaryText: (_ status: HomeSummaryStatus) -> String? = { _ in nil }
    /// One of the frontend's own strings by its key (`state.default.unavailable`,
    /// `ui.card.update.installing`), for the few an entity's state is written with. `nil` leaves
    /// the frontend's English.
    public var frontendString: (_ key: String) -> String? = { _ in nil }
    /// The words the home dashboard's strategies write into it, which name its summaries too.
    public var home = HomeDashboardStrings()

    public init() {}
}
