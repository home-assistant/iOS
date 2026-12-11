import Foundation
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// `.sharedState`: the privacy switch is read from the settings store, which these tests replace.
@MainActor
@Suite(.sharedState)
struct RecentServerAlertsObserverTests {
    private enum TestError: Error {
        case offline
    }

    private static let now = ServerAlert.sample(id: "now", day: 20).date

    private func observer(
        alerts: [ServerAlert] = [],
        error: Error? = nil
    ) -> RecentServerAlertsObserver {
        RecentServerAlertsObserver(fetch: {
            if let error { throw error }
            return alerts
        }, now: { Self.now })
    }

    @Test func anAlertFromTheLastWeekIsRecent() async {
        let settings = PrivateSettingsStore()
        defer { settings.restore() }

        // Seven days before `now`, to the hour.
        let observer = observer(alerts: [ServerAlert.sample(id: "old", day: 1), ServerAlert.sample(id: "new", day: 13)])
        await observer.refresh()

        #expect(observer.hasRecentAlert)
    }

    @Test func olderAlertsAreNotRecent() async {
        let settings = PrivateSettingsStore()
        defer { settings.restore() }

        let observer = observer(alerts: [ServerAlert.sample(id: "old", day: 12)])
        await observer.refresh()

        #expect(!observer.hasRecentAlert)
    }

    /// With alert checks turned off in Privacy nothing is fetched, so nothing moves.
    @Test func turningAlertChecksOffKeepsAlertsInPlace() async {
        let settings = PrivateSettingsStore()
        defer { settings.restore() }
        Current.settingsStore.privacy.alerts = false

        var fetched = false
        let observer = RecentServerAlertsObserver(fetch: {
            fetched = true
            return [ServerAlert.sample(id: "new", day: 20)]
        }, now: { Self.now })
        await observer.refresh()

        #expect(!fetched)
        #expect(!observer.hasRecentAlert)
    }

    /// A failed check keeps what the last one found.
    @Test func aFailedCheckKeepsTheLastAnswer() async {
        let settings = PrivateSettingsStore()
        defer { settings.restore() }

        var error: Error?
        let observer = RecentServerAlertsObserver(fetch: {
            if let error { throw error }
            return [ServerAlert.sample(id: "new", day: 20)]
        }, now: { Self.now })
        await observer.refresh()
        #expect(observer.hasRecentAlert)

        error = TestError.offline
        await observer.refresh()
        #expect(observer.hasRecentAlert)
    }
}
