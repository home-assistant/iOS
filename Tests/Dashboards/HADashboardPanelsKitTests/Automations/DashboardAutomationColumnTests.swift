@testable import HADashboardPanelsKit
import SwiftUI
import Testing

@MainActor
struct DashboardAutomationColumnTests {
    @Test func opensBlocksOverEachOtherAndGoesBackOneAtATime() {
        let column = DashboardAutomationColumn()
        #expect(column.screens.isEmpty)

        column.open { Text(verbatim: "Choose") }
        column.open { Text(verbatim: "Delay") }
        let first = column.screens.first?.id
        #expect(column.screens.count == 2)

        column.back()
        #expect(column.screens.map(\.id) == [first].compactMap { $0 })

        column.back()
        #expect(column.screens.isEmpty)
    }

    @Test func goingBackFromTheFirstScreenChangesNothing() {
        let column = DashboardAutomationColumn()
        column.back()
        #expect(column.screens.isEmpty)
    }
}
