import Foundation
@testable import HADashboardUIKit
import Testing

/// How a form's values are read into the design system's fields and written back as the frontend
/// writes them.
struct DashboardSelectorValuesTests {
    @Test func aTimeIsWrittenWithItsSeconds() {
        let time = DashboardSelectorValues.time("07:05")
        #expect(time.hours == 7)
        #expect(time.minutes == 5)
        #expect(DashboardSelectorValues.timeValue(time) == "07:05:00")
    }

    @Test func aDateAndAMomentKeepTheirDayWhateverTheTimeZone() throws {
        let date = try #require(DashboardSelectorValues.date("2026-12-21"))
        #expect(DashboardSelectorValues.dateValue(date) == "2026-12-21")
        let moment = try #require(DashboardSelectorValues.dateTime("2026-12-21T18:30:15"))
        #expect(DashboardSelectorValues.dateTimeValue(moment) == "2026-12-21 18:30:15")
        #expect(DashboardSelectorValues.date("soon") == nil)
    }

    @Test func aDurationIsSentWithThePartsItsFieldShows() {
        let parsed = DashboardSelectorValues.duration(["days": 1, "hours": -2, "minutes": -30])
        #expect(parsed.isNegative)
        #expect(parsed.components.hours == 2)
        let value = DashboardSelectorValues.durationValue(
            parsed.components,
            isNegative: false,
            selector: HADashboardDurationSelector(enableDay: true)
        )
        #expect(value == ["days": 1, "hours": 2, "minutes": 30, "seconds": 0])
        #expect(DashboardSelectorValues.duration(90).components.minutes == 1)
    }

    @Test func aTargetKeepsEachKindAsAList() {
        let target = DashboardSelectorValues.target(["entity_id": "light.a", "area_id": ["kitchen", "hall"]])
        #expect(target == [.entity: ["light.a"], .area: ["kitchen", "hall"]])
        #expect(DashboardSelectorValues.targetValue([.device: ["d1"]]) == ["device_id": ["d1"]])
    }

    @Test func editorOnlyValuesRoundTripAsJSON() {
        let value: HADashboardValue = [["action": "light.turn_on", "data": ["brightness": 10]]]
        let text = DashboardSelectorValues.json(value)
        #expect(DashboardSelectorValues.jsonValue(text) == value)
        #expect(DashboardSelectorValues.jsonValue("{not json") == nil)
    }

    @Test func textTypesMapOntoTheDesignSystemsInputs() {
        #expect(DashboardSelectorView.inputType(.password) == .password)
        #expect(DashboardSelectorView.inputType(.datetimeLocal) == .text)
        #expect(DashboardSelectorView.inputType(nil) == .text)
    }

    @Test func aScriptsFieldsAreAFormSortedByKey() {
        let fields = DashboardMoreInfoScriptView.formFields([
            "fields": [
                "speed": ["name": "Speed", "required": true, "selector": ["number": ["min": 1, "max": 5]]],
                "message": ["name": "Message", "default": "Hello"],
            ],
        ])
        #expect(fields.map(\.name) == ["message", "speed"])
        #expect(fields[0].kind == .selector(.text(HADashboardTextSelector())))
        #expect(fields[1].isRequired)
        #expect(HADashboardFormField.initialData(for: fields) == ["message": "Hello", "speed": 1])
    }
}
