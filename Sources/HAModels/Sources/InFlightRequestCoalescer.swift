import Foundation

public actor InFlightRequestCoalescer<Value: Sendable> {
    private var tasks: [String: Task<Value, Never>] = [:]

    public init() {}

    public func value(
        for key: String,
        _ operation: @escaping @Sendable () async -> Value
    ) async -> Value {
        let task: Task<Value, Never>
        if let existing = tasks[key] {
            task = existing
        } else {
            task = Task { await operation() }
            tasks[key] = task
        }
        return await withTaskCancellationHandler {
            await task.value
        } onCancel: {
            task.cancel()
        }
    }
}
