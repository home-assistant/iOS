@testable import HADashboardPanelsKit
import Testing

@MainActor
struct DashboardCardMoveQueueTests {
    @Test func aMoveWaitsForTheOneBeforeIt() async {
        let queue = DashboardCardMoveQueue()
        var steps: [String] = []
        queue.add(server: "home", urlPath: "rooms") {
            steps.append("first begins")
            for _ in 0 ..< 20 {
                await Task.yield()
            }
            steps.append("first ends")
        }
        await queue.add(server: "home", urlPath: "rooms") { steps.append("second") }.value
        #expect(steps == ["first begins", "first ends", "second"])
    }

    @Test func anotherDashboardsMovesDoNotWait() async {
        let queue = DashboardCardMoveQueue()
        let (gate, opener) = AsyncStream<Void>.makeStream()
        let held = queue.add(server: "home", urlPath: "rooms") {
            for await _ in gate {}
        }
        var isDone = false
        await queue.add(server: "home", urlPath: nil) { isDone = true }.value
        #expect(isDone)
        isDone = false
        await queue.add(server: "cabin", urlPath: "rooms") { isDone = true }.value
        #expect(isDone)
        opener.finish()
        await held.value
    }
}
