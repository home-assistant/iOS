#if !os(macOS)
import Foundation
import Shared

/// CarPlay throws an exception, taking the app down, when a push, pop, presentation or dismissal
/// fails and no completion was passed. Pass this one instead so a failure is only logged.
enum CarPlayCompletion {
    static let logFailure: (Bool, Error?) -> Void = { _, error in
        if let error {
            Current.Log.error("CarPlay template transition failed: \(error)")
        }
    }
}
#endif
