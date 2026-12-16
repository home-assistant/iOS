@testable import HomeAssistant
@testable import Shared
import SwiftUI
import Testing
import UIKit

/// The complication editor's icon picker: its row opens a searchable list of every icon, picking one
/// selects it and closes the list, and cancelling keeps the selection.
@MainActor
struct IconSearchPickerTests {
    /// The selection the picker is bound to.
    private final class Selection {
        var icon: MaterialDesignIcons = .thermometerIcon
    }

    private func show(_ selection: Selection) async -> SwiftUIScreenDriver {
        await SwiftUIScreenDriver.show(List {
            IconSearchPicker(
                selectedIcon: Binding(get: { selection.icon }, set: { selection.icon = $0 }),
                tintColor: .red,
                title: "Icon"
            )
        })
    }

    private func open(_ driver: SwiftUIScreenDriver) async throws {
        let labels = await driver.accessibilityLabels()
        // The row reads its title and the selected icon's name together.
        let label = try #require(labels.first { $0.hasPrefix("Icon") })
        try await #require(driver.tapButton(titled: label))
        try await #require(driver.waitUntil { driver.presented != nil })
    }

    @Test func searchingAndPickingAnIconSelectsIt() async throws {
        let selection = Selection()
        let driver = await show(selection)
        defer { driver.close() }
        try await open(driver)

        await driver.search("lightbulb_on_outl")
        try await #require(driver.tapButton(titled: MaterialDesignIcons.lightbulbOnOutlineIcon.name))

        #expect(selection.icon == .lightbulbOnOutlineIcon)
        await #expect(driver.waitUntil { driver.presented == nil })
    }

    @Test func cancellingKeepsTheSelection() async throws {
        let selection = Selection()
        let driver = await show(selection)
        defer { driver.close() }
        try await open(driver)

        try await #require(driver.tapBarButton(titled: L10n.cancelLabel))

        await #expect(driver.waitUntil { driver.presented == nil })
        #expect(selection.icon == .thermometerIcon)
    }
}
