#if !os(macOS)
import BackgroundTasks
import Foundation

/// The parts of `BGTaskScheduler` the background refreshers use, so a test can capture what they
/// register and submit instead of handing it to the system.
protocol BackgroundTaskScheduling {
    func register(
        forTaskWithIdentifier identifier: String,
        using queue: DispatchQueue?,
        launchHandler: @escaping (BGTask) -> Void
    ) -> Bool
    func submit(_ taskRequest: BGTaskRequest) throws
}

extension BGTaskScheduler: BackgroundTaskScheduling {}
#endif
