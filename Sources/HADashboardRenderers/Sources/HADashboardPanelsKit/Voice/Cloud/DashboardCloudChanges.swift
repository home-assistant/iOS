import HADashboardUIKit
import SwiftUI

/// The switches of a Cloud page that were just flipped and wait for the server: each shows what
/// the user chose until the status says the same, or goes back when the server refused, with what
/// it said.
@MainActor
final class DashboardCloudChanges: ObservableObject {
    /// What the user chose, by switch, until the status is read again.
    @Published private(set) var pending: [String: Bool] = [:]
    /// What the server said of the last change it refused.
    @Published var errorMessage: String?

    /// A switch's value and what flipping it does.
    ///
    /// - Parameters:
    ///   - key: what tells this switch from the page's others.
    ///   - current: what the status says.
    ///   - send: asks the server for the change; what it answers when it refuses, with the words
    ///     to say when it gave none.
    ///   - onChange: tells whoever holds the status to read it again.
    func binding(
        _ key: String,
        current: Bool,
        send: @escaping (Bool) async -> String?,
        onChange: @escaping () -> Void
    ) -> Binding<Bool> {
        Binding(
            get: { self.pending[key] ?? current },
            set: { newValue in
                guard newValue != (self.pending[key] ?? current) else {
                    return
                }
                self.pending[key] = newValue
                Task {
                    if let failure = await send(newValue) {
                        self.pending[key] = nil
                        self.errorMessage = failure
                    } else {
                        onChange()
                    }
                }
            }
        )
    }

    /// The status was read again: it says what the switches show.
    func statusChanged() {
        pending = [:]
    }
}
