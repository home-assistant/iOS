@testable import HomeAssistant
@testable import Shared
import SwiftUI
import Testing

/// Picking options by tapping their rows: a single choice replaces the previous one, and with
/// several allowed a tap toggles the option in and out.
@MainActor
struct SelectionOptionViewInteractionTests {
    private final class Store {
        var single: String?
        var multiple: Set<String> = []
    }

    private let options = [
        SelectionOption(value: "kitchen", title: "Kitchen", subtitle: nil),
        SelectionOption(value: "garage", title: "Garage", subtitle: "Detached"),
    ]

    /// Taps the row whose label mentions `title`.
    private func tap(_ title: String, in driver: SwiftUIScreenDriver) async throws {
        let labels = await driver.accessibilityLabels()
        let label = try #require(labels.first { $0.contains(title) })
        await #expect(driver.tapButton(titled: label))
    }

    @Test func aTapTogglesAnOptionWhenSeveralAreAllowed() async throws {
        let store = Store()
        let driver = await SwiftUIScreenDriver.show(
            SelectionOptionView(
                options: options,
                multipleSelection: Binding(get: { store.multiple }, set: { store.multiple = $0 })
            ),
            size: CGSize(width: 390, height: 600)
        )
        defer { driver.close() }

        try await tap("Kitchen", in: driver)
        try await tap("Garage", in: driver)
        #expect(store.multiple == ["kitchen", "garage"])

        try await tap("Kitchen", in: driver)
        #expect(store.multiple == ["garage"])
    }

    @Test func aTapPicksTheOnlyChoice() async throws {
        let store = Store()
        let driver = await SwiftUIScreenDriver.show(
            SelectionOptionView(
                options: options,
                selection: Binding(get: { store.single }, set: { store.single = $0 })
            ),
            size: CGSize(width: 390, height: 600)
        )
        defer { driver.close() }

        try await tap("Garage", in: driver)
        #expect(store.single == "garage")
        try await tap("Kitchen", in: driver)
        #expect(store.single == "kitchen")
    }
}
