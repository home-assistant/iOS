import Foundation

extension WebViewController {
    // WebKit can lose a reply when its GPU process stops responding. A task group
    // would still wait for the missing callback after cancellation. A one-shot stream
    // lets the caller leave and ignores a late reply without retaining the controller.
    static func webKitReply<Value: Sendable>(
        by deadline: ContinuousClock.Instant = .now + .seconds(3),
        _ start: (@escaping @Sendable (Value?) -> Void) -> Void
    ) async -> Value? {
        guard !Task.isCancelled, deadline > .now else { return nil }
        let (replies, source) = AsyncStream<Value>.makeStream(bufferingPolicy: .bufferingOldest(1))
        let timer = Task {
            try? await Task.sleep(until: deadline, clock: .continuous)
            source.finish()
        }
        defer { timer.cancel() }
        start { value in
            if let value { source.yield(value) }
            source.finish()
        }
        var reader = replies.makeAsyncIterator()
        let result = await reader.next()
        return Task.isCancelled || deadline <= .now ? nil : result
    }
}
