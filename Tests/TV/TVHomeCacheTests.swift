import Foundation
@testable import Shared
import Testing
@testable import TVApp

/// What is kept of a home for the next launch.
struct TVHomeCacheTests {
    private func contents(_ name: String) -> DashboardCacheContents {
        DashboardCacheContents(responses: ["name": .string(name)], dashboards: [:], entities: [])
    }

    @Test func theLastOneSavedStays() async {
        let serverId = UUID().uuidString
        for name in ["first", "second", "third"] {
            TVHomeCache.save(contents(name), serverId: serverId)
        }
        let saved = await TVHomeCache.load(serverId: serverId)
        #expect(saved?.responses == ["name": .string("third")])
        TVHomeCache.remove(serverId: serverId)
    }

    /// Signing out while it is being saved leaves nothing behind.
    @Test func oneThatIsRemovedStaysAway() async {
        let serverId = UUID().uuidString
        TVHomeCache.save(contents("home"), serverId: serverId)
        TVHomeCache.remove(serverId: serverId)
        let saved = await TVHomeCache.load(serverId: serverId)
        #expect(saved == nil)
    }
}
