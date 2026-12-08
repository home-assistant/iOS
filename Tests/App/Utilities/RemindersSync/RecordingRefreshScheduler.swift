import BackgroundTasks
@testable import HomeAssistant

/// Records the refresh requests submitted and cancelled, optionally refusing submissions.
final class RecordingRefreshScheduler: RemindersSyncRefreshScheduling {
    var submitError: Error?
    private(set) var submitted: [BGTaskRequest] = []
    private(set) var cancelled: [String] = []

    func submit(_ taskRequest: BGTaskRequest) throws {
        submitted.append(taskRequest)
        if let submitError {
            throw submitError
        }
    }

    func cancel(taskRequestWithIdentifier identifier: String) {
        cancelled.append(identifier)
    }
}
