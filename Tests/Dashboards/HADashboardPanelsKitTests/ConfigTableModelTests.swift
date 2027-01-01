import Combine
import Foundation
@testable import HADashboardPanelsKit
import os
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

    @Test func theNewestTableIsTheOneShown() async throws {
        let model = ConfigTableModel<String>()
        let hasBegun = OSAllocatedUnfairLock(initialState: false)
        let finish = DispatchSemaphore(value: 0)
        let slow = Task {
            await model.build {
                hasBegun.withLock { $0 = true }
                // Held until the newer one is shown, and no longer than that can take.
                _ = finish.wait(timeout: .now() + 10)
                return "older"
            }
        }
        // The older build has begun before the newer one is asked for.
        try await SlowSaveServer<Void>.wait(until: { hasBegun.withLock { $0 } }, "The older table was not built")
        await model.build { "newer" }
        #expect(model.table == "newer")
        finish.signal()
        await slow.value
        #expect(model.table == "newer")
    }

    @Test func theTableIsBuiltAwayFromTheMainThread() async {
        let model = ConfigTableModel<Bool>()
        await model.build { Thread.isMainThread }
        #expect(model.table == false)
    }
}
