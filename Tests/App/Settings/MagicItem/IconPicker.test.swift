@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing

/// The icon pickers' triggers, in both styles, and the row each icon is listed with. The searchable
/// lists themselves open in sheets.
@MainActor
struct IconPickerTests {
    @Test func triggersOpenTheirLists() async {
        let driver = await SwiftUIScreenDriver.show(List {
            IconPicker(
                selectedIcon: .constant(.lightbulbIcon),
                selectedColor: .constant(.orange),
                style: .row(title: "Icon")
            )
            IconPicker(selectedIcon: .constant(nil), selectedColor: .constant(.blue))
            IconSearchPicker(selectedIcon: .constant(.thermometerIcon), tintColor: .red, title: "Icon")
        })
        defer { driver.close() }
        #expect(driver.rowCount(inSection: 0) == 3)

        for row in 0 ..< 3 {
            await driver.tapRow(IndexPath(item: row, section: 0))
            await driver.dismissPresented()
        }
    }

    @Test func iconRowsShowTheIconOnceOnScreen() async {
        let driver = await SwiftUIScreenDriver.show(List {
            IconPickerRow(icon: .lightbulbIcon)
            IconPickerRow(icon: .thermometerIcon)
        })
        defer { driver.close() }
        #expect(driver.rowCount(inSection: 0) == 2)
    }

    /// The list sheet filters icons by name once two letters are typed; picking one stores it and
    /// closes the sheet, and the close button closes it without picking.
    @Test func theListPicksASearchedIcon() async throws {
        final class Box {
            var icon: MaterialDesignIcons? = .lightbulbIcon
        }
        let box = Box()
        let driver = await SwiftUIScreenDriver.show(List {
            IconPicker(
                selectedIcon: Binding(get: { box.icon }, set: { box.icon = $0 }),
                selectedColor: .constant(.orange),
                style: .row(title: "Icon")
            )
        })
        defer { driver.close() }

        // The picker is a plain button inside its row, so it is activated rather than the row tapped.
        let labels = await driver.accessibilityLabels()
        let label = try #require(labels.first { $0.hasPrefix("Icon") })
        try await #require(driver.tapButton(titled: label))
        await #expect(driver.waitUntil { driver.presented != nil })
        await #expect(driver.waitUntil { driver.rows.count > 100 })
        // The close button is the sheet's only bar button.
        try #require(driver.barButtons.count == 1)
        await driver.tapBarButton(0)
        await #expect(driver.waitUntil { driver.presented == nil })

        try await #require(driver.tapButton(titled: label))
        await #expect(driver.waitUntil { driver.rows.count > 100 })
        await driver.search("mdi:thermometer-chevron-up")
        await #expect(driver.waitUntil { driver.rows.count == 1 })
        await driver.tapRow(IndexPath(item: 0, section: 0))
        await #expect(driver.waitUntil { driver.presented == nil })
        #expect(box.icon == .thermometerChevronUpIcon)
    }

    @Test(arguments: [
        "door_open",
        "door-open",
        "mdi:door-open",
        "MDI:Door-Open",
        "door open",
        "  door-open  ",
    ])
    func searchMatchesTheHomeAssistantSpellingOfAnIconName(term: String) {
        let icons: [MaterialDesignIcons] = [.doorIcon, .doorOpenIcon, .doorClosedIcon, .lightbulbIcon]
        #expect(icons.filtered(bySearchTerm: term) == [.doorOpenIcon])
    }

    @Test(arguments: ["", "d", "mdi:", "mdi:d", " - "])
    func searchShorterThanTwoCharactersListsEveryIcon(term: String) {
        let icons: [MaterialDesignIcons] = [.doorIcon, .doorOpenIcon, .lightbulbIcon]
        #expect(icons.filtered(bySearchTerm: term) == icons)
    }
}
