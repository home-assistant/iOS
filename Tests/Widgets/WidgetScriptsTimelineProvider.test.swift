@testable import HomeAssistant

import Foundation
import GRDB
@testable import Shared
import SharedTesting
import Testing
import WidgetKit

/// The scripts the Scripts widget offers before it is set up, and the mock it shows in the gallery.
///
/// `.isolatedEnvironment`: the database and servers the provider reads are installed per test.
@Suite(.isolatedEnvironment)
struct WidgetScriptsTimelineProviderTests {
    private func installScripts() async throws {
        let servers = FakeServerManager()
        _ = servers.add(identifier: .init(rawValue: "home"), serverInfo: .fake())
        Current.servers = servers
        let database = try SettingsTestDatabase.make()
        try await database.write { db in
            for (entityId, name) in [("script.morning", "Good morning"), ("script.night", "Good night")] {
                try HAAppEntity(
                    id: ServerEntity.uniqueId(serverId: "home", entityId: entityId),
                    entityId: entityId,
                    serverId: "home",
                    domain: "script",
                    name: name,
                    icon: nil,
                    rawDeviceClass: nil
                ).insert(db)
            }
            try HAAppEntity(
                id: ServerEntity.uniqueId(serverId: "home", entityId: "light.kitchen"),
                entityId: "light.kitchen",
                serverId: "home",
                domain: "light",
                name: "Kitchen",
                icon: nil,
                rawDeviceClass: nil
            ).insert(db)
        }
        Current.database = { database }
    }

    /// A tile runs its script through an intent that looks the script up by its identifier, so the
    /// scripts a widget offers on its own have to carry the one the script picker knows them by.
    /// With the entity ID in its place the lookup found nothing, and a tap did nothing.
    @available(iOS 17, *)
    @Test func aWidgetNeverSetUpOffersScriptsItsTilesCanRun() async throws {
        try await installScripts()
        let provider = WidgetScriptsAppIntentTimelineProvider()

        let timeline = await provider.timeline(for: WidgetScriptsAppIntent(), in: WidgetTestTimelineContext())
        let scripts = try #require(timeline.entries.first?.scripts)
        #expect(Set(scripts.map(\.id)) == ["home-script.morning", "home-script.night"])
        #expect(Set(scripts.map(\.entityId)) == ["script.morning", "script.night"])
        #expect(scripts.allSatisfy { $0.serverId == "home" })

        let resolved = try await IntentScriptAppEntityQuery().entities(for: scripts.map(\.id))
        #expect(Set(resolved.map(\.entityId)) == ["script.morning", "script.night"])

        let snapshot = await provider.snapshot(for: WidgetScriptsAppIntent(), in: WidgetTestTimelineContext())
        #expect(Set(snapshot.scripts.map(\.id)) == Set(scripts.map(\.id)))
    }

    @available(iOS 17, *)
    @Test func noMoreScriptsAreOfferedThanAsked() async throws {
        try await installScripts()

        let scripts = await WidgetScriptsAppIntentTimelineProvider.suggestedScripts(limit: 1)
        #expect(scripts.count == 1)
    }

    /// The gallery is drawn from a mock, never from the scripts of the user's servers.
    @available(iOS 17, *)
    @Test func theGalleryShowsMockedScripts() async throws {
        try await installScripts()
        let provider = WidgetScriptsAppIntentTimelineProvider()
        let gallery = WidgetTestTimelineContext(family: .systemSmall, isPreview: true)

        let snapshot = await provider.snapshot(for: WidgetScriptsAppIntent(), in: gallery)
        let timeline = await provider.timeline(for: WidgetScriptsAppIntent(), in: gallery)
        let placeholder = provider.placeholder(in: gallery)

        for entry in [snapshot, placeholder] + timeline.entries {
            #expect(!entry.scripts.isEmpty)
            #expect(entry.scripts.allSatisfy { $0.entityId.hasPrefix("script.preview_") })
        }
    }
}
