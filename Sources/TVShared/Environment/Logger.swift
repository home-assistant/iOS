import Foundation
import os

/// Writes to the system's log, under the names the iPhone app's logger uses.
///
/// What is logged is private unless it was built to be read: an address or an entity's name says
/// something about a home.
public struct Logger {
    private let logger = os.Logger(subsystem: Bundle.main.bundleIdentifier ?? "HomeAssistant", category: "TV")

    public func info(_ message: @autoclosure () -> Any) {
        let message = String(describing: message())
        logger.info("\(message, privacy: .private)")
    }

    public func error(_ message: @autoclosure () -> Any) {
        let message = String(describing: message())
        logger.error("\(message, privacy: .private)")
    }
}
