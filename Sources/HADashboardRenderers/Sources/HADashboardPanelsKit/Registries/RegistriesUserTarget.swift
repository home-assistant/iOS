import HADashboardUIKit
import SwiftUI

/// What the users page presents: the dialog that adds a user, a user's details, or the dialogs
/// that change a user's password or username.
enum RegistriesUserTarget: Identifiable {
    case add
    case details(ConfigUser)
    case changePassword(ConfigUser)
    case changeUsername(ConfigUser)

    var id: String {
        switch self {
        case .add: "add"
        case let .details(user): "details-\(user.id)"
        case let .changePassword(user): "password-\(user.id)"
        case let .changeUsername(user): "username-\(user.id)"
        }
    }
}
