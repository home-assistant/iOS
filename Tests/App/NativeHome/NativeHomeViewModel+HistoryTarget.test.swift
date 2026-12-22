import Foundation
import HADashboardUIKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// The sources the history page opens on again, kept per server as the frontend keeps them.
///
/// `.sharedState`: the target is kept in the standard defaults.
@Suite(.sharedState)
@MainActor
struct NativeHomeViewModelHistoryTargetTests {
    @Test func theLastSourcesAreKeptPerServerAndForgottenWhenEmpty() {
        let kitchen = NativeHomeViewModel(server: ServerFixture.standard)
        let other = NativeHomeViewModel(server: ServerFixture.withRemoteConnection)
        defer {
            kitchen.lastHistoryTarget = nil
            other.lastHistoryTarget = nil
        }
        let target = HistoryTarget(entityIds: ["light.kitchen"], areaIds: ["kitchen"])

        kitchen.lastHistoryTarget = target

        #expect(kitchen.lastHistoryTarget == target)
        #expect(other.lastHistoryTarget == nil)

        kitchen.lastHistoryTarget = HistoryTarget()
        #expect(kitchen.lastHistoryTarget == nil)
    }
}
