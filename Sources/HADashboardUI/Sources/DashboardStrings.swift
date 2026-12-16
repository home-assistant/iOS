import Foundation

/// The words a dashboard shows that are its own, not the server's: labels of controls, and what
/// it says when something is missing.
///
/// The renderer has no translations of its own. Whoever shows a dashboard hands these over in the
/// user's language; the defaults are English, for previews and tests.
public struct DashboardStrings {
    public var ok = "OK"
    public var cancel = "Cancel"
    public var entityNotFound = "Entity not found"
    public var areaNotFound = "Area not found"
    public var details = "Details"
    public var run = "Run"
    public var press = "Press"
    public var historyAndSettings = "History and settings"
    public var logbookEmpty = "No activity found."

    // What stands in for something with no native version.
    public var cardNotAvailable = "Card not available"
    public var cardNotAvailableMessage: (_ type: String) -> String = { "The \"\($0)\" card has no native version yet." }
    public var rowNotAvailable = "Row not available"

    // Cards that stand in for the whole dashboard.
    public var startingMessage = "Home Assistant is starting, please wait…"
    public var recoveryModeHeader = "Recovery mode activated"
    public var recoveryModeDescription = "Home Assistant is running in recovery mode."

    // Controls.
    public var coverOpen = "Open"
    public var coverStop = "Stop"
    public var coverClose = "Close"
    public var mode = "Mode"
    public var fanMode = "Fan mode"
    public var preset = "Preset"
    public var power = "Power"
    public var source = "Source"
    public var effect = "Effect"
    public var currentTemperature = "Current temperature"
    public var currentHumidity = "Current humidity"
    public var vacuumStart = "Start"
    public var vacuumPause = "Pause"
    public var vacuumStop = "Stop"
    public var vacuumLocate = "Locate"
    public var vacuumCleanSpot = "Clean spot"
    public var vacuumReturnHome = "Return to dock"
    public var updateInstalledVersion = "Installed version"
    public var updateLatestVersion = "Latest version"
    public var updateBackup = "Create backup before updating"
    public var alarmEnterCode = "Enter code"
    public var alarmCode = "Code"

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
    /// The words the home dashboard's strategies write into it, which name its summaries too.
    public var home = HomeDashboardStrings()

    public init() {}
}
