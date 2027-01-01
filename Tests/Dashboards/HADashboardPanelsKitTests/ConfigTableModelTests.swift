import Combine
import Foundation
@testable import HADashboardPanelsKit
import Testing

/// A settings list's table is built off the main actor, and shown only when it says something new.
@MainActor
struct ConfigTableModelTests {
    @Test func theTableIsShownOnceForTheSameRows() async {
        let model = ConfigTableModel<[String]>()
        #expect(model.table == nil)
        var changes = 0
        let watching = model.objectWillChange.sink { changes += 1 }
        await model.build { ["morning"] }
        await model.build { ["morning"] }
        #expect(model.table == ["morning"])
        #expect(changes == 1)
        await model.build { ["morning", "evening"] }
        #expect(model.table == ["morning", "evening"])
        #expect(changes == 2)
        watching.cancel()
    }

    @Test func theNewestTableIsTheOneShown() async {
        let model = ConfigTableModel<String>()
        let (gate, open) = AsyncStream<Void>.makeStream()
        let slow = Task {
            await model.build {
                Thread.sleep(forTimeInterval: 0.3)
                return "older"
            }
        }
        // The older build has begun before the newer one is asked for.
        Task {
            await Task.yield()
            open.finish()
        }
        for await _ in gate {}
        await model.build { "newer" }
        await slow.value
        #expect(model.table == "newer")
    }

    @Test func theTableIsBuiltAwayFromTheMainThread() async {
        let model = ConfigTableModel<Bool>()
        await model.build { Thread.isMainThread }
        #expect(model.table == false)
    }
}
