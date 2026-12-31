import Foundation

public enum OrderedBoundedTasks {
    public static func run<Value: Sendable>(
        count: Int,
        maxConcurrent: Int,
        deadline: TimeInterval,
        operation: @escaping @Sendable (Int) async -> Value
    ) async -> [Int: Value] {
        guard count > 0 else { return [:] }
        return await withTaskGroup(of: (position: Int, value: Value)?.self) { group in
            var next = 0
            while next < min(max(maxConcurrent, 1), count) {
                let position = next
                group.addTask { await (position, operation(position)) }
                next += 1
            }
            group.addTask {
                try? await Task.sleep(nanoseconds: UInt64(max(deadline, 0) * 1_000_000_000))
                return nil
            }
            var results: [Int: Value] = [:]
            for await result in group {
                guard let result else { break }
                results[result.position] = result.value
                if results.count == count {
                    break
                }
                if next < count {
                    let position = next
                    group.addTask { await (position, operation(position)) }
                    next += 1
                }
            }
            group.cancelAll()
            return results
        }
    }
}
