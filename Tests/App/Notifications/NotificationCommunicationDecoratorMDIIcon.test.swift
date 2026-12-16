import Intents
@testable import Shared
import Testing

/// The default avatar renderer draws a Material Design icon, whose font only ships in the app bundle,
/// so it is exercised from the hosted test target.
struct NotificationCommunicationDecoratorMDIIconTests {
    private final class EmptyCache: NotificationIconCache {
        func data(forKey key: String) -> Data? { nil }
        func setData(_ data: Data, forKey key: String) {}
    }

    @Test func theDefaultRendererDrawsTheSendersIcon() async {
        let decorator = NotificationCommunicationDecoratorImpl(cache: EmptyCache())
        let info = NotificationSenderInfo(
            source: .mdi(
                name: "mdi:door",
                background: .blue,
                foreground: .white,
                colorString: nil,
                iconColorString: nil
            ),
            senderName: "Front Door"
        )

        let intent = await decorator.buildIntent(sender: info, title: "Front Door", body: "Opened", api: nil)

        #expect(intent.sender?.image != nil)
        #expect(intent.conversationIdentifier == "ha-sender:front door:mdi:door|default|white")
    }
}
