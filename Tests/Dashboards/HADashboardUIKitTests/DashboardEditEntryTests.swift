@testable import HADashboardUIKit
import SwiftUI
import Testing

/// The way from a card to its dashboard's editor.
@MainActor
struct DashboardEditEntryTests {
    @Test func thereIsNoneUntilTheAppSetsOne() {
        var environment = EnvironmentValues()
        #expect(environment.dashboardEditEntry?.title == nil)

        var opened = 0
        environment.dashboardEditEntry = DashboardEditEntry(title: "Edit dashboard") { opened += 1 }
        #expect(environment.dashboardEditEntry?.title == "Edit dashboard")
        environment.dashboardEditEntry?()
        #expect(opened == 1)
    }
}
