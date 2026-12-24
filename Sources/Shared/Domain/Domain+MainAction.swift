import Foundation

public extension Domain {
    /// The primary service to call when activating this domain.
    /// Returns nil for domains that don't have a single main action (e.g., sensors).
    /// A group has no services of its own, so its toggle is addressed to `serviceDomain`.
    var mainAction: Service? {
        switch self {
        case .automation:
            return .trigger
        case .button, .inputButton:
            return .press
        case .scene, .script:
            return .turnOn
        case .cover, .fan, .inputBoolean, .light, .switch, .humidifier, .valve, .group:
            return .toggle
        case .lock:
            return nil // Lock requires state-aware action (lock/unlock)
        case .sensor, .binarySensor, .zone, .person, .camera, .todo, .climate,
             .airQuality, .alarmControlPanel, .alert, .assistSatellite, .calendar, .conversation, .date,
             .dateTime, .deviceTracker, .event, .geoLocation, .image, .inputDatetime, .inputNumber,
             .inputSelect, .inputText, .lawnMower, .mediaPlayer, .notify, .number, .remote, .schedule,
             .select, .siren, .stt, .sun, .text, .time, .tts, .update, .vacuum, .wakeWord, .waterHeater,
             .weather, .counter, .timer, .timerList, .aiTask, .configurator, .imageProcessing, .infrared, .plant,
             .radioFrequency, .tag:
            return nil // Read-only or complex domains
        }
    }

    /// The domain's main action (`mainAction`) offered as a behavior of its own on the customization
    /// screen, where "toggle" doesn't already spell it out: press a button, activate a scene, run a
    /// script, trigger an automation. `nil` for a domain whose main action is the toggle itself —
    /// "Toggle" covers that — and for one with no main action at all.
    ///
    /// The frontend's "toggle" presses a button and activates a scene too, so those get both
    /// entries; a script's and an automation's toggle do something else (stop a running script,
    /// enable or disable the automation), which is why the main action is offered at all.
    var explicitMainAction: Service? {
        guard let mainAction, mainAction != .toggle else { return nil }
        return mainAction
    }

    func mainAction(state: String) -> Service? {
        guard mainAction == .toggle, !state.isEmpty else { return mainAction }
        return toggleService(state: state)
    }

    /// What the customization screen calls `explicitMainAction`: "Press" for a button, "Activate"
    /// for a scene, "Run" for a script, "Trigger" for an automation.
    var mainActionName: String? {
        switch self {
        case .button, .inputButton:
            return L10n.Widgets.Action.Name.press
        case .scene:
            return L10n.Widgets.Action.Name.activate
        case .script:
            return L10n.Widgets.Action.Name.run
        case .automation:
            return L10n.Widgets.Action.Name.trigger
        default:
            return nil
        }
    }
}
