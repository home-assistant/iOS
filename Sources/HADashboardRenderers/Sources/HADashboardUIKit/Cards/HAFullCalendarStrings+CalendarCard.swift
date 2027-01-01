extension HAFullCalendarStrings {
    /// The calendar's words from the dashboard's.
    init(_ strings: CalendarCardStrings) {
        self.init(
            today: strings.today,
            allDay: strings.allDay,
            noEvents: strings.noEvents,
            addEvent: strings.addEvent,
            previous: strings.previous,
            next: strings.next,
            month: strings.month,
            day: strings.day,
            list: strings.list
        )
    }
}
