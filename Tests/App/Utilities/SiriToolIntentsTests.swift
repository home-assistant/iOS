import AppIntents
@testable import HomeAssistant
@testable import Shared
import Testing

struct SiriToolIntentsTests {
    @Test func everyToolSaysWhatItDoes() {
        guard #available(iOS 27.0, *) else { return }
        let descriptions: [IntentDescription] = [
            GetEntityStateAppIntent.description,
            ShowEntityDetailsAppIntent.description,
            TurnOnOffEntityAppIntent.description,
            OpenCloseEntityAppIntent.description,
            SetBrightnessAppIntent.description,
            SetTemperatureAppIntent.description,
            LockEntityAppIntent.description,
            SceneAppIntent.description,
            ScriptAppIntent.description,
            AutomationAppIntent.description,
            AssistPromptAppIntent.description,
            GetCameraSnapshotAppIntent.description,
            GetCalendarEventsAppIntent.description,
            GetRemindersAppIntent.description,
            OpenPageAppIntent.description,
            AddEntityToAppIntent.description,
            UpdateSensorsAppIntent.description,
            ReloadWidgetsAppIntent.description,
            OpenAppSettingsAppIntent.description,
        ]
        let texts = descriptions.map { String(localized: $0.descriptionText) }

        #expect(texts.allSatisfy { !$0.isEmpty })
        #expect(Set(texts).count == texts.count)
    }

    @Test func everyToolIsNamedAndBuildsWithoutValues() {
        guard #available(iOS 27.0, *) else { return }
        let tools: [any AppIntent] = [
            GetEntityStateAppIntent(),
            ShowEntityDetailsAppIntent(),
            TurnOnOffEntityAppIntent(),
            OpenCloseEntityAppIntent(),
            SetBrightnessAppIntent(),
            SetTemperatureAppIntent(),
            LockEntityAppIntent(),
            SceneAppIntent(),
            ScriptAppIntent(),
            AutomationAppIntent(),
            AssistPromptAppIntent(),
            GetCameraSnapshotAppIntent(),
            GetCalendarEventsAppIntent(),
            GetRemindersAppIntent(),
            OpenPageAppIntent(),
            AddEntityToAppIntent(),
            UpdateSensorsAppIntent(),
            ReloadWidgetsAppIntent(),
            OpenAppSettingsAppIntent(),
        ]
        let titles = tools.map { String(localized: type(of: $0).title) }

        #expect(titles.allSatisfy { !$0.isEmpty })
        #expect(Set(titles).count == titles.count)
    }
}
