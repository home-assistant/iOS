import Foundation
import HADashboardPanelsKit

/// What the Z-Wave dashboard says in place of the network when the integration's entry could not
/// be set up (`_renderErrorScreen`).
enum ZWaveJSEntryError {
    /// The states the dashboard draws the error for (`ERROR_STATES`).
    static let states: [ConfigEntryState] = [.migrationError, .setupError, .setupRetry]

    /// "<what the state is called>: <why>", the reason left out when the server gave none.
    static func text(of entry: ConfigEntry, strings: DashboardZWaveJSStrings) -> String {
        let state = switch entry.state {
        case .migrationError: strings.entryStateMigrationError
        case .setupError: strings.entryStateSetupError
        default: strings.entryStateSetupRetry
        }
        return [state, entry.reason].compactMap { $0 }.joined(separator: ": ")
    }
}
