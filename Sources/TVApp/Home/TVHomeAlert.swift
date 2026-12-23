import Shared

/// Something to say or ask over the dashboards.
enum TVHomeAlert: Identifiable {
    /// An action whose configuration says to ask first.
    case confirm(DashboardConfirmationRequest, question: String)
    /// Something the TV has no version of yet.
    case unavailable
    /// The server refused an action, or could not be reached for it.
    case failed(reason: String)

    var id: String {
        switch self {
        case let .confirm(_, question): "confirm-\(question)"
        case .unavailable: "unavailable"
        case let .failed(reason): "failed-\(reason)"
        }
    }

    var title: String {
        switch self {
        case let .confirm(_, question): question
        case .unavailable: L10n.TvApp.Unavailable.title
        case .failed: L10n.errorLabel
        }
    }

    var message: String? {
        switch self {
        case .confirm: nil
        case .unavailable: L10n.TvApp.Unavailable.message
        case let .failed(reason): reason
        }
    }
}
