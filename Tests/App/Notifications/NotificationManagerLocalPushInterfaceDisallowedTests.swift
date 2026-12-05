@testable import HomeAssistant
@testable import Shared
import Testing

/// The local push interface used where local push is switched off for testing Live Activities: every
/// server reports local push as unsupported and nothing is ever started.
struct NotificationManagerLocalPushInterfaceDisallowedTests {
    @Test func everyServerIsUnsupportedAndNothingIsObserved() {
        let interface = NotificationManagerLocalPushInterfaceDisallowed()
        let server = IdleWebViewController.loopbackServer()

        guard case .unsupported = interface.status(for: server) else {
            Issue.record("expected local push to be unsupported")
            return
        }

        var notified = false
        let token = interface.addObserver(for: server) { _ in notified = true }
        interface.retryLocalPush(for: server, reason: .appOpen)
        interface.scheduleAppOpenLocalPushRetries()
        token.cancel()

        #expect(!notified)
        guard case .unsupported = interface.status(for: server) else {
            Issue.record("expected local push to stay unsupported")
            return
        }
    }
}
