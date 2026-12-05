import Foundation
import HAKit
@testable import Shared
import Testing

/// Building each domain's capabilities straight from an entity reads the same attributes as
/// building them from the attribute dictionary.
struct DomainEntityCapabilitiesTests {
    private func entity(_ entityId: String, attributes: [String: Any]) throws -> HAEntity {
        try HAEntity(
            entityId: entityId,
            state: "on",
            lastChanged: Date(),
            lastUpdated: Date(),
            attributes: attributes,
            context: .init(id: "context", userId: nil, parentId: nil)
        )
    }

    @Test func capabilitiesFromAnEntityMatchItsAttributes() throws {
        let cover: [String: Any] = ["supported_features": 15, "current_position": 40]
        try #expect(
            CoverCapabilities(entity: entity("cover.garage", attributes: cover)) ==
                CoverCapabilities(attributes: cover)
        )

        let fan: [String: Any] = ["supported_features": 1, "percentage": 50, "percentage_step": 25]
        try #expect(FanCapabilities(entity: entity("fan.ceiling", attributes: fan)) == FanCapabilities(attributes: fan))

        let light: [String: Any] = ["supported_color_modes": ["brightness"], "brightness": 128]
        try #expect(
            LightCapabilities(entity: entity("light.desk", attributes: light)) ==
                LightCapabilities(attributes: light)
        )

        let lock: [String: Any] = ["supported_features": 1]
        let lockCapabilities = try LockCapabilities(entity: entity("lock.door", attributes: lock))
        #expect(lockCapabilities == LockCapabilities(attributes: lock))
        #expect(lockCapabilities.supportsOpen)
    }

    @Test func activeStatesForDomainsWithTheirOwnRules() {
        #expect(EntityStateActive.isActive(domain: .lawnMower, state: "Mowing"))
        #expect(!EntityStateActive.isActive(domain: .lawnMower, state: "Docked"))
        #expect(EntityStateActive.isActive(domain: .timer, state: "ACTIVE"))
        #expect(!EntityStateActive.isActive(domain: .timer, state: "idle"))
        #expect(EntityStateActive.isActive(domain: .camera, state: "streaming"))
        #expect(!EntityStateActive.isActive(domain: .camera, state: "idle"))
        #expect(EntityStateActive.isActive(domain: nil, state: "anything"))
    }

    @Test func locationTriggerTimeouts() {
        #expect(LocationUpdateTrigger.Manual.oneShotTimeout(maximum: 30) == 25)
        #expect(LocationUpdateTrigger.Manual.oneShotTimeout(maximum: 2) == 1)
        #expect(LocationUpdateTrigger.RegionEnter.oneShotTimeout(maximum: nil) == 20)
        #expect(LocationUpdateTrigger.BackgroundFetch.oneShotTimeout(maximum: nil) == 10)
        #expect(LocationUpdateTrigger.Unknown.oneShotTimeout(maximum: nil) == 10)
    }

    @Test func assistRunsCarryConversationAndDevice() {
        let voice = AssistRequests.assistByVoiceTypedSubscription(
            preferredPipelineId: nil,
            audioSampleRate: 16000,
            conversationId: "conversation",
            hassDeviceId: "device",
            tts: true
        )
        #expect(voice.request.data["conversation_id"] as? String == "conversation")
        #expect(voice.request.data["device_id"] as? String == "device")

        let text = AssistRequests.assistByTextTypedSubscription(
            preferredPipelineId: nil,
            inputText: "hello",
            conversationId: "conversation",
            hassDeviceId: "device",
            tts: false
        )
        #expect(text.request.data["conversation_id"] as? String == "conversation")
        #expect(text.request.data["device_id"] as? String == "device")
    }

    @Test func panelResponsesDecodeTheirFields() throws {
        let panel = try HAPanelResponse(data: .dictionary([
            "component_name": "lovelace",
            "icon": "mdi:home",
            "title": "Home",
            "config": "dashboard",
            "url_path": "home",
        ]))
        #expect(panel.componentName == "lovelace")
        #expect(panel.icon == "mdi:home")
        #expect(panel.title == "Home")
        #expect(panel.config == "dashboard")
        #expect(panel.urlPath == "home")
    }
}
