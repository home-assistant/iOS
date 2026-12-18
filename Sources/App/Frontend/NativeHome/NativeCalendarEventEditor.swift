import HADashboardUI
import Shared
import SwiftUI

/// An event's editor (`dialog-calendar-event-editor`), drawn as the system's forms are: for a new
/// event, the calendar it goes in; what it is, all day or not, when it starts and ends, how it
/// repeats, where, and its description. A change to a repeating event asks which occurrences it
/// is about.
struct NativeCalendarEventEditor: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dismiss) private var dismiss
    /// The event changed; `nil` for a new one.
    let event: CalendarEvent?
    /// The calendars a new event can go in.
    let calendars: [CalendarSource]

    @State private var draft: CalendarEventDraft
    @State private var entityId: String
    /// How it repeats, as the editor chooses it; `nil` for no repeat.
    @State private var repeatFrequency: CalendarRepeatFrequency?
    @State private var repeatInterval: Int
    /// A rule richer than the editor offers, kept unless the repeat is changed.
    @State private var customRule: String?
    @State private var isConfirmingRange = false
    @State private var isSaving = false
    @State private var error: String?

    init(event: CalendarEvent?, day: Date, calendars: [CalendarSource], calendar: Calendar) {
        self.event = event
        self.calendars = calendars
        let draft = event.map { CalendarEventDraft(event: $0, calendar: calendar) }
            ?? .new(on: day, now: Date(), calendar: calendar)
        self._draft = State(initialValue: draft)
        self._entityId = State(initialValue: event?.entityId ?? calendars.first?.entityId ?? "")
        let repeating = CalendarRepeat(rrule: draft.rrule)
        let isCustom = draft.rrule.map { repeating == nil || CalendarRepeat.isRicher($0) } ?? false
        self._repeatFrequency = State(initialValue: isCustom ? nil : repeating?.frequency)
        self._repeatInterval = State(initialValue: repeating?.interval ?? 1)
        self._customRule = State(initialValue: isCustom ? draft.rrule : nil)
    }

    private var calendar: Calendar {
        var calendar = Calendar.current
        calendar.timeZone = context.presenter.timeZone
        return calendar
    }

    var body: some View {
        NavigationStack {
            Form {
                if event == nil, calendars.count > 1 {
                    Picker(L10n.NativeHome.Calendar.calendar, selection: $entityId) {
                        ForEach(calendars) { source in
                            Text(source.name).tag(source.entityId)
                        }
                    }
                }
                Section {
                    TextField(L10n.NativeHome.Calendar.summary, text: $draft.summary)
                    TextField(L10n.NativeHome.Calendar.location, text: $draft.location)
                }
                Section {
                    Toggle(L10n.NativeHome.Calendar.allDay, isOn: $draft.isAllDay)
                    DatePicker(
                        L10n.NativeHome.Calendar.start,
                        selection: Binding(get: { draft.start }, set: { start in
                            // The end moves with the start, keeping the event's length.
                            let length = draft.end.timeIntervalSince(draft.start)
                            draft.start = start
                            draft.end = start.addingTimeInterval(max(length, 0))
                        }),
                        displayedComponents: draft.isAllDay ? [.date] : [.date, .hourAndMinute]
                    )
                    DatePicker(
                        L10n.NativeHome.Calendar.end,
                        selection: $draft.end,
                        in: draft.start...,
                        displayedComponents: draft.isAllDay ? [.date] : [.date, .hourAndMinute]
                    )
                }
                .environment(\.timeZone, calendar.timeZone)
                Section {
                    Picker(L10n.NativeHome.Calendar.repeat, selection: Binding(
                        get: { customRule != nil ? "custom" : repeatFrequency?.rawValue ?? "" },
                        set: { value in
                            customRule = nil
                            repeatFrequency = CalendarRepeatFrequency(rawValue: value)
                        }
                    )) {
                        Text(L10n.NativeHome.Calendar.repeatNone).tag("")
                        ForEach(CalendarRepeatFrequency.allCases, id: \.self) { frequency in
                            Text(NativeCalendarRepeatText.name(of: frequency)).tag(frequency.rawValue)
                        }
                        if customRule != nil {
                            Text(L10n.NativeHome.Calendar.repeatCustom).tag("custom")
                        }
                    }
                    if repeatFrequency != nil {
                        Stepper(
                            L10n.NativeHome.Calendar.repeatInterval(repeatInterval),
                            value: $repeatInterval,
                            in: 1 ... 99
                        )
                    }
                }
                Section(L10n.NativeHome.Calendar.description) {
                    TextField(L10n.NativeHome.Calendar.description, text: $draft.description, axis: .vertical)
                        .lineLimit(3 ... 10)
                }
            }
            .navigationTitle(event == nil ? L10n.NativeHome.Calendar.addEvent : L10n.NativeHome.Calendar.editEvent)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(L10n.NativeHome.Calendar.save) {
                        if let event, event.isRecurring {
                            isConfirmingRange = true
                        } else {
                            save(range: nil)
                        }
                    }
                    .disabled(!draft.isValid || entityId.isEmpty || isSaving)
                    .confirmationDialog(
                        L10n.NativeHome.Calendar.recurringUpdatePrompt,
                        isPresented: $isConfirmingRange,
                        titleVisibility: .visible
                    ) {
                        Button(L10n.NativeHome.Calendar.thisEvent) {
                            save(range: .thisEvent)
                        }
                        Button(L10n.NativeHome.Calendar.thisAndFuture) {
                            save(range: .thisAndFuture)
                        }
                    }
                }
            }
            .alert(
                L10n.errorLabel,
                isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } }),
                presenting: error
            ) { _ in
                Button(L10n.okLabel, role: .cancel) {}
            } message: { message in
                Text(message)
            }
        }
    }

    private func save(range: CalendarRecurrenceRange?) {
        var draft = draft
        draft.rrule = customRule ?? repeatFrequency
            .map { CalendarRepeat(frequency: $0, interval: repeatInterval).rrule }
        let payload = draft.event(calendar: calendar)
        let action: CalendarEventAction = if let event, let uid = event.uid {
            .update(entityId: event.entityId, uid: uid, recurrenceId: event.recurrenceId, range: range, event: payload)
        } else {
            .create(entityId: entityId, event: payload)
        }
        isSaving = true
        Task {
            error = await context.changeCalendarEvent(action)
            isSaving = false
            if error == nil {
                dismiss()
            }
        }
    }
}

#Preview {
    NativeCalendarEventEditor(
        event: nil,
        day: Date(),
        calendars: [CalendarSource(entityId: "calendar.home", name: "Home", colorIndex: 1, features: 7)],
        calendar: .current
    )
    .environmentObject(DashboardPreviewFixtures.context)
}
