import Foundation
@testable import Shared
import Testing

struct HAWatchConnectivityObservableTests {
    private final class Received: @unchecked Sendable {
        private let lock = NSLock()
        private var values: [String] = []

        func append(_ value: String) {
            lock.lock()
            values.append(value)
            lock.unlock()
        }

        var all: [String] {
            lock.lock()
            defer { lock.unlock() }
            return values
        }
    }

    @Test func replacingTheWholeStoreKeepsOnlyTheNewHandlers() {
        let queue = DispatchQueue(label: "observable-test")
        let observable = HAWatchConnectivity.Observable<Int>()
        let received = Received()

        observable.store[.init(queue: queue)] = { received.append("old \($0)") }
        observable.store = [.init(queue: queue): { received.append("new \($0)") }]
        observable.notify(7)
        queue.sync {}

        #expect(observable.store.count == 1)
        #expect(received.all == ["new 7"])
    }
}
