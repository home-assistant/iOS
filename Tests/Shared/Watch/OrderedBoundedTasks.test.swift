import Foundation
@testable import Shared
import Testing

struct OrderedBoundedTasksTests {
    private actor Log {
        private(set) var started: [Int] = []
        private(set) var inFlight = 0
        private(set) var mostInFlight = 0

        func start(_ position: Int) {
            started.append(position)
            inFlight += 1
            mostInFlight = max(mostInFlight, inFlight)
        }

        func finish() {
            inFlight -= 1
        }
    }

    @Test func startsTheTasksInRankOrder() async {
        let log = Log()
        let results = await OrderedBoundedTasks.run(count: 6, maxConcurrent: 1, deadline: 10) { position in
            await log.start(position)
            await log.finish()
            return position * 10
        }

        let started = await log.started
        #expect(started == [0, 1, 2, 3, 4, 5])
        #expect(results == [0: 0, 1: 10, 2: 20, 3: 30, 4: 40, 5: 50])
    }

    @Test func neverRunsMoreThanTheLimitAtOnceAndAdmitsByRank() async {
        let log = Log()
        let results = await OrderedBoundedTasks.run(count: 8, maxConcurrent: 3, deadline: 10) { position in
            await log.start(position)
            try? await Task.sleep(nanoseconds: UInt64(5_000_000 * (8 - position)))
            await log.finish()
            return position
        }

        let started = await log.started
        let mostInFlight = await log.mostInFlight
        #expect(results.count == 8)
        #expect(mostInFlight <= 3)
        #expect(Set(started.prefix(3)) == [0, 1, 2])
        #expect(Array(started.dropFirst(3)) == [3, 4, 5, 6, 7])
    }

    @Test func stopsAtTheDeadlineWithWhatFinished() async {
        let log = Log()
        let results = await OrderedBoundedTasks.run(count: 4, maxConcurrent: 2, deadline: 0.2) { position in
            await log.start(position)
            if position > 0 {
                try? await Task.sleep(nanoseconds: 10_000_000_000)
            }
            return position
        }

        let started = await log.started
        #expect(results == [0: 0])
        #expect(started.contains(2))
        #expect(!started.contains(3))
    }

    @Test func nothingToRun() async {
        let results = await OrderedBoundedTasks.run(count: 0, maxConcurrent: 2, deadline: 1) { $0 }
        #expect(results.isEmpty)
    }
}
