import BackgroundTasks
import Foundation

/// The parts of `BGTaskScheduler` the background refreshers use, so a test can capture what they
/// register and submit instead of handing it to the system, and run a launch handler with a task of
/// its own: the system creates every `BGTask` itself.
protocol BackgroundTaskScheduling {
    func registerRefresh(
        forTaskWithIdentifier identifier: String,
        using queue: DispatchQueue?,
        launchHandler: @escaping (BackgroundRefreshTask) -> Void
    ) -> Bool
    func submit(_ taskRequest: BGTaskRequest) throws
}

extension BGTaskScheduler: BackgroundTaskScheduling {
    func registerRefresh(
        forTaskWithIdentifier identifier: String,
        using queue: DispatchQueue?,
        launchHandler: @escaping (BackgroundRefreshTask) -> Void
    ) -> Bool {
        register(forTaskWithIdentifier: identifier, using: queue, launchHandler: launchHandler)
    }
}
