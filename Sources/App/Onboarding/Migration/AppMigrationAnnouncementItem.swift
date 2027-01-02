import Foundation
import Shared

/// What moving to the new app means for the user, as the announcement lists it.
enum AppMigrationAnnouncementItem: CaseIterable, Identifiable {
    case newApp
    case easyTransfer
    case setup

    var id: Self {
        self
    }

    var icon: MaterialDesignIcons {
        switch self {
        case .newApp: .homeAssistantIcon
        case .easyTransfer: .transferIcon
        case .setup: .serverNetworkIcon
        }
    }

    var title: String {
        switch self {
        case .newApp: L10n.AppMigration.Announcement.Item.NewApp.title
        case .easyTransfer: L10n.AppMigration.Announcement.Item.EasyTransfer.title
        case .setup: L10n.AppMigration.Announcement.Item.Setup.title
        }
    }

    var explanation: String {
        switch self {
        case .newApp: L10n.AppMigration.Announcement.Item.NewApp.explanation
        case .easyTransfer: L10n.AppMigration.Announcement.Item.EasyTransfer.shortStepsExplanation
        case .setup: L10n.AppMigration.Announcement.Item.Setup.explanation
        }
    }
}
