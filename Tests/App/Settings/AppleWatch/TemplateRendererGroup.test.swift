import Foundation
import HAKit
import HAKit_Mocks
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// Shared state: each renderer looks its API up through `Current.api(for:)` from a timer on the main
/// run loop, outside the test's task, so the API cache is swapped globally.
@Suite(.sharedState)
@MainActor
struct TemplateRendererGroupTests {
    @Test func publishesEachRenderUnderItsTemplate() async throws {
        try await withConnection { server, connection in
            let group = TemplateRendererGroup { TemplateRenderer(server: server) }
            group.update(templates: ["{{ 7 * 6 }}", "Just text"], skipDelay: true)
            // Plain text needs no server, while the template is left out until it renders.
            #expect(group.rendered == ["Just text": "Just text"])

            try await #require(waitUntil { connection.pendingSubscriptions.count == 1 })
            let subscription = try #require(connection.pendingSubscriptions.last)
            #expect(subscription.request.data["template"] as? String == "{{ 7 * 6 }}")
            subscription.handler(subscription.cancellable, HAData(value: ["result": 42]))
            await #expect(waitUntil { group.rendered["{{ 7 * 6 }}"] == "42" })
            #expect(group.rendered["Just text"] == "Just text")
        }
    }

    @Test func aFailedRenderIsLeftOut() async throws {
        try await withConnection { server, connection in
            let group = TemplateRendererGroup { TemplateRenderer(server: server) }
            group.update(templates: ["{{ 1 }}"], skipDelay: true)
            try await #require(waitUntil { connection.pendingSubscriptions.count == 1 })
            let subscription = try #require(connection.pendingSubscriptions.last)

            subscription.handler(subscription.cancellable, HAData(value: ["result": 1]))
            try await #require(waitUntil { group.rendered["{{ 1 }}"] == "1" })

            subscription.handler(subscription.cancellable, HAData(value: ["error": "Bad template"]))
            await #expect(waitUntil { group.rendered.isEmpty })
        }
    }

    @Test func keepsTemplatesStillInTheSetAndDropsTheRest() async throws {
        try await withConnection { server, connection in
            let group = TemplateRendererGroup { TemplateRenderer(server: server) }
            group.update(templates: ["{{ 1 }}", "Kept"], skipDelay: true)
            try await #require(waitUntil { connection.pendingSubscriptions.count == 1 })

            // The same set again starts nothing new.
            group.update(templates: ["{{ 1 }}", "Kept"], skipDelay: true)
            #expect(connection.pendingSubscriptions.count == 1)

            group.update(templates: ["Kept"])
            #expect(group.rendered == ["Kept": "Kept"])
            #expect(connection.pendingSubscriptions[0].cancellable.wasCancelled)
        }
    }

    private func withConnection(_ body: (Server, HAMockConnection) async throws -> Void) async throws {
        let previousServers = Current.servers
        let servers = FakeServerManager()
        Current.servers = servers
        let server = servers.add(identifier: .init(rawValue: UUID().uuidString), serverInfo: .fake())
        let api = HomeAssistantAPI(server: server)
        let connection = HAMockConnection()
        api.connection = connection
        Current.setCachedApi(api, for: server.identifier)
        defer {
            Current.resetAPICache(for: [server.identifier])
            Current.servers = previousServers
        }
        try await body(server, connection)
    }

    /// Polls `condition`, handing the main thread back to its run loop between checks so the
    /// renderers' timers and main-queue callbacks run.
    private func waitUntil(timeout: TimeInterval = 10, _ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition() {
            if Date() > deadline { return false }
            try? await Task.sleep(nanoseconds: 10_000_000)
        }
        return true
    }
}
