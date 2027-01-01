@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

/// How an event's repeat reads under its time.
struct DashboardCalendarRepeatTextTests {
    private let strings = DashboardPanelStrings()

    @Test func anEventThatDoesNotRepeatSaysNothing() {
        #expect(DashboardCalendarRepeatText.text(nil, strings: strings) == nil)
    }

    @Test func aRuleOfOnlyAFrequencyIsItsName() {
        #expect(DashboardCalendarRepeatText.text("FREQ=DAILY", strings: strings) == "Daily")
        #expect(DashboardCalendarRepeatText.text("RRULE:FREQ=WEEKLY", strings: strings) == "Weekly")
        #expect(DashboardCalendarRepeatText.text("FREQ=MONTHLY;INTERVAL=1", strings: strings) == "Monthly")
    }

    @Test func anIntervalOverOneFollowsTheFrequency() {
        #expect(
            DashboardCalendarRepeatText.text("FREQ=YEARLY;INTERVAL=2", strings: strings)
                == "Yearly · Repeat interval: 2"
        )
    }

    @Test func aRuleThatSaysMoreThanTheEditorCanIsCustom() {
        #expect(DashboardCalendarRepeatText.text("FREQ=WEEKLY;BYDAY=MO,WE", strings: strings) == "Custom")
        #expect(DashboardCalendarRepeatText.text("FREQ=DAILY;COUNT=5", strings: strings) == "Custom")
        #expect(DashboardCalendarRepeatText.text("FREQ=HOURLY", strings: strings) == "Custom")
    }

    @Test func theWordsComeFromTheStringsTheHostGave() {
        var translated = DashboardPanelStrings()
        translated.calendarRepeatWeekly = "Wekelijks"
        translated.calendarRepeatInterval = { "elke \($0)" }
        translated.calendarRepeatCustom = "Aangepast"

        let text = DashboardCalendarRepeatText.text("FREQ=WEEKLY;INTERVAL=3", strings: translated)
        #expect(text == "Wekelijks · elke 3")
        #expect(DashboardCalendarRepeatText.text("FREQ=WEEKLY;UNTIL=20270101", strings: translated) == "Aangepast")
    }

    @Test(arguments: CalendarRepeatFrequency.allCases)
    func everyFrequencyHasAName(frequency: CalendarRepeatFrequency) {
        let names = CalendarRepeatFrequency.allCases.map { DashboardCalendarRepeatText.name(of: $0, strings: strings) }
        let name = DashboardCalendarRepeatText.name(of: frequency, strings: strings)

        #expect(!name.isEmpty)
        #expect(names.filter { $0 == name }.count == 1)
    }
}
