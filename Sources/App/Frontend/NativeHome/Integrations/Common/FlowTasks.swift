import Foundation

/// Work that goes on for as long as a flow is there, whichever of its pages is shown: what a page does
/// in a `.task` ends when another page covers it. A flow keeps one as a `@StateObject`, which is freed
/// when the flow is left.
@MainActor
final class FlowTasks: ObservableObject {
    private var tasks: [String: Task<Void, Never>] = [:]

    /// What is done once the flow is left.
    var onEnd: (@MainActor () -> Void)?

    deinit {
        tasks.values.forEach { $0.cancel() }
        if let onEnd {
            Task { @MainActor in onEnd() }
        }
    }

    /// Starts something once: again under the same name it goes on as it is.
    func start(_ name: String, _ work: @escaping @MainActor () async -> Void) {
        guard tasks[name] == nil else {
            return
        }
        tasks[name] = Task { await work() }
    }
}
