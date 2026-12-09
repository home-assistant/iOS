@testable import Shared
import Testing
import UserNotifications

struct NotificationActionTests {
    @Test func anSFSymbolsIconBecomesTheActionsIcon() {
        let action = NotificationAction(identifier: "OPEN", title: "Open", icon: "sfsymbols:door.left.hand.open")
        #expect(action.action.icon != nil)
    }

    @Test func anyOtherIconIsLeftOff() {
        let action = NotificationAction(identifier: "OPEN", title: "Open", icon: "mdi:door")
        #expect(action.action.icon == nil)
    }
}
