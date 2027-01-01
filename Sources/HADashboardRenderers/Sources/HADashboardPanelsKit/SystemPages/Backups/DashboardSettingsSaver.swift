import HADashboardUIKit
import SwiftUI

/// Saves a page's settings one save at a time: what is changed while one is on its way is saved
/// after it, even when it is changed back to what the server held before. The server ends with the
/// latest choice, whatever order its answers would have come in.
@MainActor
final class DashboardSettingsSaver<Value: Equatable>: ObservableObject {
    /// What the server holds, as far as it said; `nil` until it is read.
    @Published private(set) var saved: Value?
    /// The latest choice, while it is not saved.
    private var wanted: Value?
    private var isSaving = false

    /// Takes what the server was read to hold.
    func read(_ value: Value) {
        saved = value
    }

    /// Whether the server is not known to hold a choice: it holds another, or is being sent one.
    func needsSaving(_ value: Value) -> Bool {
        guard let saved else {
            return false
        }
        return isSaving || saved != value
    }

    /// Saves a choice, after the one on its way if there is one. It goes on when the page is left.
    ///
    /// - Parameter onFailure: Called with what the server said and the choice it refused, unless a
    ///   later choice is saved in its place.
    func save(
        _ value: Value,
        send: @escaping @MainActor (Value) async -> Result<HADashboardValue, SystemPagesServerError>,
        onFailure: @escaping @MainActor (SystemPagesServerError, Value) -> Void
    ) {
        wanted = value
        guard !isSaving else {
            return
        }
        isSaving = true
        Task {
            // After a failure the server may hold either: the latest choice is sent whatever it is.
            var isUnsure = false
            while let next = wanted, isUnsure || next != saved {
                switch await send(next) {
                case .success:
                    saved = next
                    isUnsure = false
                case let .failure(error):
                    isUnsure = true
                    if wanted == next {
                        wanted = nil
                        onFailure(error, next)
                    }
                }
            }
            wanted = nil
            isSaving = false
        }
    }
}
