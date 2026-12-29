import Foundation
import HAKit
import HAKit_Mocks
@testable import HomeAssistant
import SharedTesting
import Testing

/// A subscription asked for once ends with the connection it was made on: HAKit drops it without a
/// word, and whoever waits for its messages would wait for ever.
@MainActor
struct DashboardOneTimeSubscriptionTests {
    private let connection = WidgetStubConnection(respond: { _ in .failure(widgetStubUnexpected) })

    /// Moves the connection to `state`, and lets what listens on the main queue hear of it.
    private func move(to state: HAConnectionState) async {
        connection.state = state
        NotificationCenter.default.post(
            name: HAConnectionState.didTransitionToStateNotification,
            object: connection
        )
        await withCheckedContinuation { continuation in
            DispatchQueue.main.async {
                continuation.resume()
            }
        }
    }

    @Test(arguments: [HAConnectionState.disconnected(reason: .disconnected), .connecting])
    func aDropIsSaidOnce(state: HAConnectionState) async {
        var losses = 0
        let subscription = DashboardOneTimeSubscription(
            token: HAMockCancellable {},
            connection: connection,
            lost: { losses += 1 }
        )
        await move(to: .ready(version: "1.0"))
        #expect(losses == 0)

        // By the time a drop is heard of, the connection may already be on its way back.
        await move(to: state)
        await move(to: .disconnected(reason: .disconnected))
        #expect(losses == 1)
        withExtendedLifetime(subscription) {}
    }

    /// A subscription made while the connection opens goes out once it is open: that is no drop.
    @Test func aConnectionBeingOpenedIsNotADrop() async {
        connection.state = .connecting
        var losses = 0
        let subscription = DashboardOneTimeSubscription(
            token: HAMockCancellable {},
            connection: connection,
            lost: { losses += 1 }
        )
        await move(to: .authenticating)
        await move(to: .ready(version: "1.0"))
        #expect(losses == 0)

        await move(to: .connecting)
        #expect(losses == 1)
        withExtendedLifetime(subscription) {}
    }

    @Test func aConnectionThatCannotBeOpenedIsADrop() async {
        connection.state = .connecting
        var losses = 0
        let subscription = DashboardOneTimeSubscription(
            token: HAMockCancellable {},
            connection: connection,
            lost: { losses += 1 }
        )
        await move(to: .disconnected(reason: .disconnected))
        #expect(losses == 1)
        withExtendedLifetime(subscription) {}
    }

    @Test func aCancelledSubscriptionSaysNothingOfADrop() async {
        var losses = 0
        var cancellations = 0
        let subscription = DashboardOneTimeSubscription(
            token: HAMockCancellable { cancellations += 1 },
            connection: connection,
            lost: { losses += 1 }
        )
        subscription.cancel()
        await move(to: .disconnected(reason: .disconnected))
        #expect(losses == 0)
        #expect(cancellations == 1)
    }
}
