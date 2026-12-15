import AppIntents
@testable import HomeAssistant
import Testing

struct SchemaEntityShortcutsVisibilityTests {
    @Test func indexedSchemaEntitiesStayOutOfShortcuts() {
        guard #available(iOS 27.0, *) else { return }
        #expect(CalendarSchemaEntity.isAssistantOnly)
        #expect(CalendarEventSchemaEntity.isAssistantOnly)
        #expect(ReminderListSchemaEntity.isAssistantOnly)
    }

    @Test func theServerListHasAReadableName() {
        let name = String(localized: IntentServerAppEntity.typeDisplayRepresentation.name)
        #expect(name == "Server")
    }
}
