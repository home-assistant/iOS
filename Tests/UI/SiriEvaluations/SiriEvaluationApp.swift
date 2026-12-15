#if canImport(SiriEvaluations) && !targetEnvironment(macCatalyst)
import Foundation
import SiriEvaluations

@available(iOS 27.3, *)
enum SiriEvaluationApp {
    static let spokenName = "Home Assistant"
    static let alternativeNames = ["HA", "Hass"]

    static let definitions = IntentDefinitions(
        bundleIdentifier: ProcessInfo.processInfo.environment["SIRI_EVALUATIONS_BUNDLE_ID"]
            ?? "io.robbie.HomeAssistant.dev"
    )

    static let turnOnOff = definitions.intents["TurnOnOffEntityAppIntent"]
    static let openClose = definitions.intents["OpenCloseEntityAppIntent"]
    static let setBrightness = definitions.intents["SetBrightnessAppIntent"]
    static let setTemperature = definitions.intents["SetTemperatureAppIntent"]
    static let getEntityState = definitions.intents["GetEntityStateAppIntent"]
    static let showEntityDetails = definitions.intents["ShowEntityDetailsAppIntent"]
    static let updateSensors = definitions.intents["UpdateSensorsIntent"]
    static let openAppSettings = definitions.intents["OpenAppSettingsAppIntent"]
    static let assistPrompt = definitions.intents["AssistIntent"]
    static let activateScene = definitions.intents["SceneAppIntent"]
    static let runScript = definitions.intents["ScriptAppIntent"]
    static let triggerAutomation = definitions.intents["AutomationAppIntent"]
    static let lock = definitions.intents["LockEntityAppIntent"]
    static let cameraSnapshot = definitions.intents["GetCameraImageIntent"]
    static let getReminders = definitions.intents["GetRemindersAppIntent"]
    static let openPage = definitions.intents["OpenPageIntent"]
    static let addEntityTo = definitions.intents["AddEntityToAppIntent"]
    static let reloadWidgets = definitions.intents["ReloadWidgetsAppIntent"]
    static let createReminder = definitions.intents["CreateReminderSchemaIntent"]
    static let updateReminder = definitions.intents["UpdateReminderSchemaIntent"]
    static let deleteReminders = definitions.intents["DeleteRemindersSchemaIntent"]
    static let createEvent = definitions.intents["CreateEventSchemaIntent"]
    static let deleteEvent = definitions.intents["DeleteEventSchemaIntent"]

    static let controllableEntity = definitions.entities["ControllableEntityAppEntity"]
    static let openableEntity = definitions.entities["OpenableEntityAppEntity"]
    static let dimmableLight = definitions.entities["DimmableLightAppEntity"]
    static let thermostat = definitions.entities["ThermostatAppEntity"]
    static let readableEntity = definitions.entities["ReadableEntityAppEntity"]
    static let indexedEntity = definitions.entities["HAAppEntityAppIntentEntity"]
    static let scene = definitions.entities["IntentSceneEntity"]
    static let script = definitions.entities["IntentScriptEntity"]
    static let automation = definitions.entities["IntentAutomationEntity"]
    static let lockEntity = definitions.entities["LockAppEntity"]
    static let server = definitions.entities["IntentServerAppEntity"]
    static let camera = definitions.entities["IntentCameraEntity"]
    static let page = definitions.entities["PageAppEntity"]
    static let reminderList = definitions.entities["ReminderListSchemaEntity"]
    static let calendar = definitions.entities["CalendarSchemaEntity"]
}
#endif
