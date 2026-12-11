import Shared
import UserNotifications

/// Registers the notification categories the app provides itself. Actions come from each
/// notification's payload, so the `DYNAMIC` category only holds a placeholder until the
/// notification content extension swaps the payload's actions in.
enum NotificationCategoryRegistrar {
    static func categories(
        isCatalyst: Bool = Current.isCatalyst,
        appConfiguration: AppConfiguration = Current.appConfiguration
    ) -> Set<UNNotificationCategory> {
        let dynamicActions: [UNNotificationAction]

        if isCatalyst {
            dynamicActions = []
        } else {
            dynamicActions = [
                UNNotificationAction(
                    identifier: "LOADING",
                    title: L10n.NotificationService.loadingDynamicActions
                ),
            ]
        }

        var categories: Set<UNNotificationCategory> = [
            UNNotificationCategory(
                identifier: "DYNAMIC",
                actions: dynamicActions,
                intentIdentifiers: []
            ),
        ]

        if appConfiguration == .fastlaneSnapshot {
            for identifier in ["CAMERA", "MAP"] {
                categories.insert(UNNotificationCategory(
                    identifier: identifier,
                    actions: [],
                    intentIdentifiers: []
                ))
            }
        }

        return categories
    }

    static func register() {
        UNUserNotificationCenter.current().setNotificationCategories(categories())
    }
}
