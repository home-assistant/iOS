import Foundation
import HAKit
@testable import Shared
import Testing

struct HACalendarRegistryColorsTests {
    private func entry(color: Any?) -> [String: Any] {
        var calendarOptions: [String: Any] = [:]
        calendarOptions["color"] = color
        return ["entity_id": "calendar.any", "options": ["calendar": calendarOptions]]
    }

    @Test func readsHexAndThemeColorsFromTheEntries() throws {
        let colors = try HACalendarRegistryColors(data: .dictionary([
            "calendar.theme": entry(color: "red"),
            "calendar.short": entry(color: "#0F0"),
            "calendar.hex": entry(color: "#AbCdEf"),
            "calendar.primary": entry(color: "primary"),
        ]))

        #expect(colors.colors == [
            "calendar.theme": "#f44336",
            "calendar.short": "#00ff00",
            "calendar.hex": "#abcdef",
            "calendar.primary": "#009ac7",
        ])
    }

    @Test func leavesOutCalendarsWithoutADrawableColor() throws {
        let colors = try HACalendarRegistryColors(data: .dictionary([
            "calendar.unset": entry(color: nil),
            "calendar.null": entry(color: NSNull()),
            "calendar.css_name": entry(color: "rebeccapurple"),
            "calendar.bad_hex": entry(color: "#12345"),
            "calendar.not_hex": entry(color: "#ggg"),
            "calendar.no_options": ["entity_id": "calendar.no_options", "options": [String: Any]()],
            "calendar.not_in_registry": NSNull(),
        ]))

        #expect(colors.colors.isEmpty)
    }

    @Test func anUnexpectedPayloadHasNoColors() throws {
        let colors = try HACalendarRegistryColors(data: .array([]))

        #expect(colors.colors.isEmpty)
    }
}
