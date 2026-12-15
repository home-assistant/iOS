import Foundation
import HAAuthKit

extension HAAuthLogger {
    /// Sends HAAuthKit's messages to the app's log, looked up for each message.
    static let networkingEnvironment = HAAuthLogger { level, message in
        let log = HANetworkingEnvironment.current.log
        switch level {
        case .verbose: log.verbose(message)
        case .info: log.info(message)
        case .error: log.error(message)
        }
    }
}
