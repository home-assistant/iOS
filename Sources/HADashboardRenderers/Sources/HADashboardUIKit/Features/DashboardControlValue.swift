import Foundation

/// The value of a slider or stepper that both the user and the server move.
///
/// While the user is dragging, the server's value is behind and must not pull the control back; and
/// each step of a drag must not become a call of its own. This holds the user's value, sends it
/// once the control has been still for a moment, and goes back to following the server after the
/// change has had time to come round.
@MainActor
final class DashboardControlValue: ObservableObject {
    @Published private(set) var value: Double = 0

    private let delay: Duration
    private var task: Task<Void, Never>?
    private var latestServerValue: Double?

    /// How long the server is given to report the change before its value is trusted again.
    private static let settleTime: Duration = .seconds(2)

    /// - Parameter delay: how long the control has to be still before its value is sent.
    init(delay: Duration = .milliseconds(300)) {
        self.delay = delay
    }

    /// Takes a value the user set, and sends it with `commit` once they have stopped.
    func set(_ newValue: Double, commit: @escaping (Double) -> Void) {
        value = newValue
        task?.cancel()
        task = Task { [weak self, delay] in
            try? await Task.sleep(for: delay)
            guard !Task.isCancelled else {
                return
            }
            commit(newValue)
            try? await Task.sleep(for: Self.settleTime)
            guard !Task.isCancelled, let self else {
                return
            }
            task = nil
            if let latestServerValue, latestServerValue != value {
                value = latestServerValue
            }
        }
    }

    /// Takes the server's value, which is followed unless the user has just set their own.
    func sync(_ serverValue: Double) {
        latestServerValue = serverValue
        guard task == nil, value != serverValue else {
            return
        }
        value = serverValue
    }
}
