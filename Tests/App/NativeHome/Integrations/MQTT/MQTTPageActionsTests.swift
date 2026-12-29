#if os(iOS)
import HADashboardPanelsKit
@testable import HomeAssistant
import SharedTesting
import SwiftUI
import Testing

/// What the MQTT page publishes and listens to.
@Suite(.sharedState)
@MainActor
struct MQTTPageActionsTests {
    @Test func aMessageIsPublishedAndARefusalIsSaid() async {
        let page = IntegrationPageDriver { host in NavigationStack { MQTTConfigPage(host: host) } }
        defer { page.screen.close() }
        await #expect(page.says("Publish"))
        await page.screen.type("home/door")
        await #expect(page.tap("Publish"))
        await #expect(page.screen.waitUntil {
            page.host.integrationsServer.mqtt.published.first?.topic == "home/door"
        })
        page.host.integrationsServer.refusal = DashboardPanelError(message: "Not connected")
        await #expect(page.tap("Publish"))
        await #expect(page.screen.waitUntil { page.screen.alert?.message == "Not connected" })
    }

    @Test func aTopicIsListenedToUntilItIsStopped() async {
        let page = IntegrationPageDriver { host in NavigationStack { MQTTConfigPage(host: host) } }
        defer { page.screen.close() }
        await #expect(page.says("Start listening"))
        await page.screen.type("home/#")
        await #expect(page.tap("Start listening"))
        await #expect(page.says("Listening to"))
        await #expect(page.says("Message "))
        await #expect(page.tap("Stop listening"))
        await #expect(page.says("Start listening"))
    }
}
#endif
