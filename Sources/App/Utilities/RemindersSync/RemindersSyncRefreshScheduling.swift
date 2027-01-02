#if !os(macOS)
import BackgroundTasks

/// Where `RemindersSyncBackgroundRefresher` submits and cancels its refresh request:
/// `BGTaskScheduler` in the app, a recording stand-in in tests (a test host can't submit one).
protocol RemindersSyncRefreshScheduling {
    func submit(_ taskRequest: BGTaskRequest) throws
    func cancel(taskRequestWithIdentifier identifier: String)
}

extension BGTaskScheduler: RemindersSyncRefreshScheduling {}
#endif
