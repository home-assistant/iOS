// swiftformat:disable hoistAwait hoistTry
import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

/// When a page is told which integration lost an entry: once nothing about deleting it is asked or
/// said any more, so that what it asks then comes after it.
@MainActor
struct RegistriesDeletedEntryTests {
    private let host = DashboardRegistriesPreviewHost()
    private let entry = ConfigEntry(entryId: "roof", domain: "solar_forecast_plus", title: "Roof")

    /// Deletes the entry as the alert that asks does, and waits for the server's answer.
    private func delete(credentialsId: String?) async -> RegistriesConfigEntryActionsModel {
        let model = RegistriesConfigEntryActionsModel(host: host) { [] }
        model.confirm(.confirmDelete(entry, credentialsId: credentialsId))
        while model.isSending {
            await Task.yield()
        }
        return model
    }

    @Test func aDeletedEntryIsTold() async {
        #expect(await delete(credentialsId: nil).deletedDomain == "solar_forecast_plus")
    }

    @Test func whatIsAskedOnTheWayComesFirst() async throws {
        let model = await delete(credentialsId: "google_1234")
        #expect(model.alert == .confirmDeleteCredentials(id: "google_1234"))
        #expect(model.deletedDomain == nil)
        model.dismissed()
        for _ in 0 ..< 100 where model.deletedDomain == nil {
            try await Task.sleep(nanoseconds: 50_000_000)
        }
        #expect(model.deletedDomain == "solar_forecast_plus")
    }

    @Test func anEntryTheServerKeepsIsNotTold() async {
        host.failure = "Not now"
        #expect(await delete(credentialsId: nil).deletedDomain == nil)
    }

    /// An alert that waited is about to be shown while the server is still asked: neither is the end of it.
    @Test func itIsNotToldWhileAnAlertIsOnItsWay() async throws {
        let (gate, open) = AsyncStream<Void>.makeStream()
        let model = RegistriesConfigEntryActionsModel(host: host) {
            for await _ in gate {}
            return []
        }
        model.alert = .notice(.reloaded)
        model.confirm(.confirmDelete(entry, credentialsId: "google_1234"))
        try await Task.sleep(for: .milliseconds(50))
        #expect(model.isSending)
        model.dismissed()
        open.finish()
        while model.isSending {
            await Task.yield()
        }
        #expect(model.deletedDomain == nil)
        for _ in 0 ..< 100 where model.alert == nil {
            try await Task.sleep(for: .milliseconds(20))
        }
        #expect(model.alert == .confirmDeleteCredentials(id: "google_1234"))
        #expect(model.deletedDomain == nil)
    }
}
