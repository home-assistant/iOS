import Foundation
@testable import HADashboardUIKit
import Testing

/// A slider's value, which the user and the server both move.
@MainActor
struct DashboardControlValueTests {
    /// Waits for a condition, for up to five seconds.
    private func waitUntil(_ condition: () -> Bool) async {
        let deadline = Date().addingTimeInterval(5)
        while !condition(), Date() < deadline {
            try? await Task.sleep(for: .milliseconds(10))
        }
    }

    @Test func theServersValueIsFollowedWhileTheUserLeavesTheControlAlone() {
        let value = DashboardControlValue()

        value.sync(40)
        value.sync(55)

        #expect(value.value == 55)
    }

    @Test func aDragIsSentOnceWhenItStopsWithItsLastValue() async {
        let value = DashboardControlValue(delay: .milliseconds(50))
        var sent: [Double] = []

        value.set(10) { sent.append($0) }
        value.set(20) { sent.append($0) }
        value.set(30) { sent.append($0) }
        await waitUntil { !sent.isEmpty }

        #expect(sent == [30])
        #expect(value.value == 30)
    }

    @Test func theServerDoesNotPullTheControlBackWhileTheChangeComesRound() async {
        let value = DashboardControlValue(delay: .milliseconds(50))
        var sent: [Double] = []

        value.set(80) { sent.append($0) }
        value.sync(20)
        await waitUntil { !sent.isEmpty }
        value.sync(25)

        #expect(sent == [80])
        #expect(value.value == 80)
    }

    @Test func afterTheChangeHadTimeToComeRoundTheServerIsFollowedAgain() async {
        let value = DashboardControlValue(delay: .milliseconds(10))

        value.set(80) { _ in }
        value.sync(70)
        // Two seconds after it was sent, the server's last word is taken.
        await waitUntil { value.value == 70 }

        #expect(value.value == 70)
        value.sync(65)
        #expect(value.value == 65)
    }
}
