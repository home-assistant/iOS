@testable import HomeAssistant
import SFSafeSymbols
@testable import Shared
import SwiftUI
import Testing
import UIKit

struct EntityFilterPickerViewTests {
    @MainActor
    @Test func testFiltersBar() async throws {
        // Mirrors the filters row shown at the top of the entity picker: each capsule keeps its
        // icon (and title when nothing is selected) so the filtered dimension stays recognisable.
        let view = VStack(alignment: .leading, spacing: 12) {
            EntityFilterPickerView(
                title: "Servers",
                icon: .serverRack,
                pickerItems: [.init(id: "1", title: "Home"), .init(id: "2", title: "Office")],
                selectedItemId: .constant("1")
            )
            EntityFilterPickerView(
                title: "Area",
                icon: .houseFill,
                pickerItems: [.init(id: "", title: "All areas"), .init(id: "kitchen", title: "Kitchen")],
                selectedItemId: .constant(nil)
            )
            EntityFilterPickerView(
                title: "Domain",
                icon: .tag,
                pickerItems: [.init(id: "", title: "All domains"), .init(id: "light", title: "Light")],
                selectedItemId: .constant("light")
            )
            EntityFilterPickerView(
                title: "Group by",
                icon: .listBulletRectangle,
                pickerItems: [
                    .init(id: "area", title: "Group by Area"),
                    .init(id: "domain", title: "Group by Domain"),
                ],
                selectedItemId: .constant("domain")
            )
        }
        .padding()
        assertLightDarkSnapshots(of: view, drawHierarchyInKeyWindow: true)
    }

    /// The taller capsule, with the filter's title above the selected value, with and without an
    /// icon and a selection.
    @MainActor
    @Test func rendersTheDescriptionStyle() {
        let items: [EntityFilterPickerView.PickerItem] = [
            .init(id: "1", title: "Home"),
            .init(id: "2", title: "Office"),
        ]
        let view = VStack {
            EntityFilterPickerView(
                title: "Server",
                icon: .serverRack,
                pickerItems: items,
                selectedItemId: .constant("2"),
                style: .descriptionContent
            )
            EntityFilterPickerView(
                title: "Server",
                pickerItems: items,
                selectedItemId: .constant(nil),
                style: .descriptionContent
            )
        }
        let controller = UIHostingController(rootView: view)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 300))
        window.rootViewController = controller
        window.isHidden = false
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }
        controller.view.layoutIfNeeded()
        #expect(controller.view.bounds.width == 390)
    }

    /// Each style's menu lists the items and picking one stores its id; in the compact style the
    /// empty id stands for no filter.
    @MainActor
    @Test func menusStoreThePickedItem() async throws {
        final class Box {
            var compact: String? = "1"
            var description: String?
        }
        let box = Box()
        let items: [EntityFilterPickerView.PickerItem] = [
            .init(id: "", title: "All"),
            .init(id: "1", title: "Home"),
            .init(id: "2", title: "Office"),
        ]
        let driver = await SwiftUIScreenDriver.show(VStack {
            EntityFilterPickerView(
                title: "Server",
                icon: .serverRack,
                pickerItems: items,
                selectedItemId: Binding(get: { box.compact }, set: { box.compact = $0 })
            )
            EntityFilterPickerView(
                title: "Area",
                icon: .houseFill,
                pickerItems: items,
                selectedItemId: Binding(get: { box.description }, set: { box.description = $0 }),
                style: .descriptionContent
            )
        })
        defer { driver.close() }
        let menus = driver.menuButtonsInViewOrder
        try #require(menus.count == 2)

        let compactTitles = await driver.menuItemTitles(of: menus[0])
        #expect(compactTitles == ["All", "Home", "Office"])
        try await #require(driver.chooseMenuItem("Office", in: menus[0]))
        #expect(box.compact == "2")
        try await #require(driver.chooseMenuItem("All", in: menus[0]))
        #expect(box.compact == nil)

        try await #require(driver.chooseMenuItem("Home", in: menus[1]))
        #expect(box.description == "1")
        // The picked item stays listed, marked as the current one.
        let descriptionTitles = await driver.menuItemTitles(of: menus[1])
        #expect(descriptionTitles == ["All", "Home", "Office"])
        try await #require(driver.chooseMenuItem("All", in: menus[1]))
        #expect(box.description == "")
    }
}
