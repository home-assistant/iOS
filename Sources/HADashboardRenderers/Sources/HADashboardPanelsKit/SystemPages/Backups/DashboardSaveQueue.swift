import SwiftUI

/// Sends the saves of a setup one after the other, in the order they were asked for, so that a slow
/// one of an earlier step is never the last to reach the server.
@MainActor
final class DashboardSaveQueue: ObservableObject {
    private var last: Task<Bool, Never>?

    /// Sends a save once the ones before it are answered; the task says whether it was saved.
    @discardableResult
    func add(_ save: @escaping @MainActor () async -> Bool) -> Task<Bool, Never> {
        let earlier = last
        let task = Task {
            _ = await earlier?.value
            return await save()
        }
        last = task
        return task
    }
}
