@testable import HomeAssistant
@testable import Shared
import SwiftUI
import Testing
import UIKit

/// The complication builder's source flow: picking a source reveals the step that follows it, the
/// entity row opens the entity picker, and Customize opens the configuration sheet.
/// Shared state: the builder resolves its server through `Current.servers` and reads entities from
/// `Current.database`.
@Suite(.sharedState)
@MainActor
struct WatchComplicationBuilderEditViewTests {
    private func withWorld(_ body: (Server) async throws -> Void) async throws {
        try await LoopbackServers.with { servers, _ in
            try await SettingsTestDatabase.with { _ in
                try await body(servers.all[0])
            }
        }
    }

    /// Waits for an element whose label starts with `prefix` and returns its label.
    private func label(startingWith prefix: String, in driver: SwiftUIScreenDriver) async -> String? {
        let deadline = Date().addingTimeInterval(10)
        while Date() < deadline {
            if let label = await driver.accessibilityLabels().first(where: { $0.hasPrefix(prefix) }) {
                return label
            }
        }
        return nil
    }

    /// A new complication shows no entity step until the entity source is picked; its row then opens
    /// the entity picker.
    @Test func pickingTheEntitySourceRevealsTheEntityPicker() async throws {
        try await withWorld { _ in
            let driver = await SwiftUIScreenDriver.show(WatchComplicationBuilderEditView(existing: nil))
            defer { driver.close() }
            let before = await driver.accessibilityLabels()
            #expect(!before.contains(L10n.EntityPicker.placeholder))

            let entityCard = await label(startingWith: L10n.Watch.Complications.Builder.sourceEntity, in: driver)
            try await driver.tapButton(titled: #require(entityCard))
            let entityRow = await label(startingWith: L10n.EntityPicker.placeholder, in: driver)
            try await driver.tapButton(titled: #require(entityRow))

            await #expect(driver.waitUntil { driver.presented != nil })
            await driver.dismissPresented()
        }
    }

    /// Once the source is set up, Customize opens the configuration sheet.
    @Test func customizeOpensTheConfigurationSheet() async throws {
        try await withWorld { server in
            let driver = await SwiftUIScreenDriver.show(WatchComplicationBuilderEditView(
                existing: WatchComplicationConfig(
                    serverId: server.identifier.rawValue,
                    kind: .entity,
                    entityId: "sensor.outside"
                )
            ))
            defer { driver.close() }
            #expect(driver.presented == nil)

            try await #require(driver.tapButton(titled: L10n.Watch.Complications.Builder.customize))

            await #expect(driver.waitUntil { driver.presented != nil })
            await driver.dismissPresented()
        }
    }
}
