import AppIntents
@testable import HomeAssistant
import Testing

struct SiriFindActionsTests {
    @Test func everyFindActionSaysWhatItReturns() {
        guard #available(iOS 17.0, *) else { return }
        let descriptions: [IntentDescription?] = [
            ControllableEntityAppEntityQuery.findIntentDescription,
            ReadableEntityAppEntityQuery.findIntentDescription,
            DimmableLightAppEntityQuery.findIntentDescription,
            ThermostatAppEntityQuery.findIntentDescription,
            LockAppEntityQuery.findIntentDescription,
            OpenableEntityAppEntityQuery.findIntentDescription,
            IntentSceneAppEntityQuery.findIntentDescription,
            IntentScriptAppEntityQuery.findIntentDescription,
            IntentAutomationAppEntityQuery.findIntentDescription,
            IntentCameraEntityQuery.findIntentDescription,
            PageAppEntityQuery.findIntentDescription,
            IntentServerAppEntity.IntentServerAppEntityQuery.findIntentDescription,
        ]
        let texts = descriptions.compactMap { $0 }.map { String(localized: $0.descriptionText) }

        #expect(texts.count == descriptions.count)
        #expect(texts.allSatisfy { !$0.isEmpty })
        #expect(Set(texts).count == texts.count)
    }

    @Test func noTwoFindActionsShareAName() {
        guard #available(iOS 17.0, *) else { return }
        let names = [
            ControllableEntityAppEntity.typeDisplayRepresentation.name,
            ReadableEntityAppEntity.typeDisplayRepresentation.name,
            DimmableLightAppEntity.typeDisplayRepresentation.name,
            ThermostatAppEntity.typeDisplayRepresentation.name,
            LockAppEntity.typeDisplayRepresentation.name,
            OpenableEntityAppEntity.typeDisplayRepresentation.name,
            IntentSceneEntity.typeDisplayRepresentation.name,
            IntentScriptEntity.typeDisplayRepresentation.name,
            IntentAutomationEntity.typeDisplayRepresentation.name,
            IntentCameraEntity.typeDisplayRepresentation.name,
            PageAppEntity.typeDisplayRepresentation.name,
            IntentServerAppEntity.typeDisplayRepresentation.name,
        ].map { String(localized: $0) }

        #expect(names.allSatisfy { !$0.isEmpty })
        #expect(Set(names).count == names.count)
    }
}
