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

    /// A recent alert only counts when it concerns this user: their app or one of their servers is in
    /// its version range, or it names no versions at all.
    @Test func aRecentAlertOnlyCountsWhenItsVersionsApply() async {
        let settings = PrivateSettingsStore()
        let previousServers = Current.servers
        let previousClientVersion = Current.clientVersion
        defer {
            settings.restore()
            Current.servers = previousServers
            Current.clientVersion = previousClientVersion
        }
        let servers = FakeServerManager(initial: 1)
        servers.all[0].info.version = Version(major: 2026, minor: 12, patch: 2)
        Current.servers = servers
        Current.clientVersion = { Version(major: 2026, minor: 12, patch: 0) }

        func hasRecentAlert(_ edit: (inout ServerAlert) -> Void) async -> Bool {
            var alert = ServerAlert.sample(id: "new", day: 20)
            edit(&alert)
            let observer = observer(alerts: [alert])
            await observer.refresh()
            return observer.hasRecentAlert
        }

        // Fixed in the Core version the server already runs.
        await #expect(!hasRecentAlert { $0.core = .init(min: nil, max: Version(major: 2026, minor: 12, patch: 1)) })
        // The server runs an affected Core version.
        await #expect(hasRecentAlert { $0.core = .init(min: nil, max: Version(major: 2026, minor: 12, patch: 2)) })
        // This app version is affected.
        await #expect(hasRecentAlert { $0.ios = .init(min: nil, max: Version(major: 2026, minor: 12, patch: 0)) })
        // Only Android is affected.
        await #expect(!hasRecentAlert { $0.android = .init(min: nil, max: Version(major: 2026)) })
        // No versions anywhere: it concerns everyone.
        await #expect(hasRecentAlert { _ in })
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
