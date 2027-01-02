import Foundation
@testable import Shared
import Testing

struct InFlightRequestCoalescerTests {
    private actor Counter {
        private(set) var calls: [String] = []

        func record(_ key: String) {
            calls.append(key)
        }
    }

    private actor Gate {
        private var isOpen = false
        private var waiters: [CheckedContinuation<Void, Never>] = []

        func wait() async {
            guard !isOpen else { return }
            await withCheckedContinuation { waiters.append($0) }
        }

        func open() {
            isOpen = true
            waiters.forEach { $0.resume() }
            waiters = []
        }
    }

    @Test func callersAskingForTheSameKeyShareOneRequest() async {
        let coalescer = InFlightRequestCoalescer<String>()
        let counter = Counter()
        let gate = Gate()
        let operation: @Sendable () async -> String = {
            await counter.record("sensor.power")
            await gate.wait()
            return "1450"
        }

        async let first = coalescer.value(for: "sensor.power", operation)
        async let second = coalescer.value(for: "sensor.power", operation)
        async let third = coalescer.value(for: "sensor.power", operation)
        try? await Task.sleep(nanoseconds: 50_000_000)
        await gate.open()

        let values = await [first, second, third]
        #expect(values == ["1450", "1450", "1450"])
        let calls = await counter.calls
        #expect(calls == ["sensor.power"])
    }

    @Test func differentKeysRunTheirOwnRequests() async {
        let coalescer = InFlightRequestCoalescer<String>()
        let counter = Counter()

        let power = await coalescer.value(for: "sensor.power") {
            await counter.record("sensor.power")
            return "1450"
        }
        let battery = await coalescer.value(for: "sensor.battery") {
            await counter.record("sensor.battery")
            return "68"
        }

        #expect(power == "1450")
        #expect(battery == "68")
        let calls = await counter.calls
        #expect(calls == ["sensor.power", "sensor.battery"])
    }

    @Test func cancellingTheCallerCancelsTheSharedRequest() async {
        let coalescer = InFlightRequestCoalescer<Bool>()
        let caller = Task {
            await coalescer.value(for: "sensor.slow") {
                try? await Task.sleep(nanoseconds: 10_000_000_000)
                return Task.isCancelled
            }
        }
        try? await Task.sleep(nanoseconds: 50_000_000)
        caller.cancel()

        let sawCancellation = await caller.value
        #expect(sawCancellation)
    }
}
