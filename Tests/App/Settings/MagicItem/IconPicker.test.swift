@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// The icon pickers' triggers, in both styles, and the row each icon is listed with. The circle opens
/// the searchable list in a sheet; the row, in a form, pushes it.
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

    /// Outside a list the circle is a button of its own: it opens the icons in a sheet.
    @Test func theCircleOpensTheIconsInASheet() async throws {
        let driver = await SwiftUIScreenDriver.show(
            IconPicker(selectedIcon: .constant(.lightbulbIcon), selectedColor: .constant(.orange)),
            inNavigationStack: false
        )
        defer {
            driver.host.dismiss(animated: false)
            driver.close()
        }
        _ = await driver.accessibilityLabels()
        let circle = try #require(Self.firstButton(in: driver.window))

        circle.accessibilityActivate()

        let opened = await driver.waitUntil { driver.presented != nil }
        #expect(opened)
        await driver.dismissPresented()
        await #expect(driver.waitUntil { driver.presented == nil })
    }

    /// The first element VoiceOver would offer as a button.
    private static func firstButton(in root: NSObject) -> NSObject? {
        var stack: [NSObject] = [root]
        while let node = stack.popLast() {
            if node.isAccessibilityElement, node.accessibilityTraits.contains(.button) {
                return node
            }
            if let elements = node.accessibilityElements as? [NSObject] {
                stack.append(contentsOf: elements.reversed())
            }
            if let view = node as? UIView {
                stack.append(contentsOf: view.subviews.reversed())
            }
        }
        return nil
    }

    @Test func iconRowsShowTheIconOnceOnScreen() async {
        let driver = await SwiftUIScreenDriver.show(List {
            IconPickerRow(icon: .lightbulbIcon)
            IconPickerRow(icon: .thermometerIcon)
        })
        defer { driver.close() }
        #expect(driver.rowCount(inSection: 0) == 2)
    }

    /// The list a row pushes filters icons by name once two letters are typed; picking one stores it
    /// and goes back.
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

        let pushed = await driver.push(IndexPath(item: 0, section: 0))
        try #require(pushed)
        await #expect(driver.waitUntil { driver.rows.count > 100 })
        await driver.search("mdi:thermometer-chevron-up")
        await #expect(driver.waitUntil { driver.rows.count == 1 })
        await driver.tapRow(IndexPath(item: 0, section: 0))
        await #expect(driver.waitUntil { driver.depth == 1 })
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
