import AppIntents
@testable import HomeAssistant
@testable import Shared
import Testing

struct SiriToolIntentsTests {
    @available(iOS 27.0, *)
    private static var tools: [any AppIntent] {
        [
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
            GetRemindersAppIntent(),
            OpenPageAppIntent(),
            AddEntityToAppIntent(),
            UpdateSensorsAppIntent(),
            ReloadWidgetsAppIntent(),
            OpenAppSettingsAppIntent(),
        ]
    }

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
        let titles = Self.tools.map { String(localized: type(of: $0).title) }

        #expect(titles.count == 18)
        #expect(titles.allSatisfy { !$0.isEmpty })
        #expect(Set(titles).count == titles.count)
    }

    @Test func everyToolIsOfferedToSiri() {
        #if canImport(AppIntents, _version: 301.2.12)
        guard #available(iOS 27.3, *) else { return }
        let offered = Self.tools.filter { $0 is any ToolIntent }

        #expect(offered.count == Self.tools.count)
        #endif
    }

    @Test func switchingDoesNotClaimToMoveCovers() {
        let text = String(localized: TurnOnOffEntityAppIntent.description.descriptionText)

        #expect(!text.localizedCaseInsensitiveContains("cover"))
    }
}
