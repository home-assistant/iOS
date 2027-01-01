@testable import HomeAssistant
import SharedTesting
import Testing

/// Work of a flow outlives its pages, and ends with the flow.
@MainActor
struct FlowTasksTests {
    @Test func workIsStartedOnceAndEndsWithTheFlow() async {
        var started = 0
        var ended = 0
        var tasks: FlowTasks? = FlowTasks()
        for _ in 0 ..< 2 {
            tasks?.start("watch") {
                started += 1
                try? await Task.sleep(for: .seconds(60))
                ended += 1
            }
        }
        for _ in 0 ..< 200 where started == 0 {
            try? await Task.sleep(for: .milliseconds(5))
        }
        #expect(started == 1)
        #expect(ended == 0)
        tasks = nil
        for _ in 0 ..< 200 where ended == 0 {
            try? await Task.sleep(for: .milliseconds(5))
        }
        #expect(ended == 1)
    }
}
