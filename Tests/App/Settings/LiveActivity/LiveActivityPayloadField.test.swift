@testable import HomeAssistant
import Testing

struct LiveActivityPayloadFieldTests {
    private var fields: [LiveActivityPayloadField] {
        LiveActivityPayloadFieldGroup.allCases.flatMap(\.fields)
    }

    @Test func everyFieldAppearsOnce() {
        let names = fields.map(\.name)
        #expect(Set(names).count == names.count)
        #expect(names.count == 21)
    }

    @Test func everyGroupHasATitleAndFields() {
        for group in LiveActivityPayloadFieldGroup.allCases {
            #expect(!group.title.isEmpty)
            #expect(!group.fields.isEmpty)
            #expect(group.id == group)
        }
    }

    @Test func everyFieldExplainsItselfAndShowsItsKeyInUse() {
        for field in fields {
            #expect(field.id == field.name)
            #expect(!field.summary.isEmpty)
            #expect(!field.discussion.isEmpty)
            #expect(field.example.hasPrefix("action: notify.mobile_app_<your_device>"))
            #expect(field.example.contains("\(field.key):"))
            #expect(field.example.contains("tag:"))
        }
    }

    @Test func liveActivityFieldsStartOrUpdateAnActivity() {
        for field in fields where field != .clearNotification {
            #expect(field.example.contains("live_update: true"), "\(field.name)")
        }
        #expect(LiveActivityPayloadField.clearNotification.example.contains("message: clear_notification"))
    }

    @Test func declarationShowsWhereTheKeyGoes() {
        #expect(LiveActivityPayloadField.message.declaration == "data:\n  message: string")
        #expect(LiveActivityPayloadField.when.declaration == "data:\n  data:\n    when: number")
        #expect(LiveActivityPayloadField.clearNotification.declaration == "data:\n  message: clear_notification")
    }
}
