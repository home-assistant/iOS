import HADashboardUI
import Shared
import SwiftUI

/// An event's details (`dialog-calendar-event-detail`), drawn as the system's forms are: what it
/// is and when, how it repeats, where, its description and its calendar, with Edit and Delete
/// where the calendar allows them.
struct NativeCalendarEventDetail: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dismiss) private var dismiss
    let event: CalendarEvent
    let source: CalendarSource?
    let color: Color
    let time: String
    let onEdit: () -> Void
    @State private var isConfirmingDelete = false
    @State private var error: String?

    private var canEdit: Bool {
        event.uid != nil && source?.supports(.updateEvent) == true
    }

    private var canDelete: Bool {
        event.uid != nil && source?.supports(.deleteEvent) == true
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                        Text(event.summary)
                            .font(.title3.bold())
                        Text(time)
                            .foregroundStyle(Color(uiColor: .secondaryLabel))
                        if let repeatText = NativeCalendarRepeatText.text(event.rrule) {
                            Label(repeatText, systemSymbol: .repeat)
                                .font(.subheadline)
                                .foregroundStyle(Color(uiColor: .secondaryLabel))
                        }
                        if event.status == .tentative {
                            Text(L10n.NativeHome.Calendar.tentative)
                                .font(.subheadline)
                                .foregroundStyle(Color(uiColor: .secondaryLabel))
                        }
                    }
                    .padding(.vertical, DesignSystem.Spaces.half)
                }
                if let location = event.location {
                    Section {
                        Label(location, systemSymbol: .mappin)
                    }
                }
                if let description = event.description {
                    Section(L10n.NativeHome.Calendar.description) {
                        HAMarkdownText(description)
                    }
                }
                if let source {
                    Section(L10n.NativeHome.Calendar.calendar) {
                        Label {
                            Text(source.name)
                        } icon: {
                            Circle()
                                .fill(color)
                                .frame(width: DesignSystem.Spaces.oneAndHalf, height: DesignSystem.Spaces.oneAndHalf)
                        }
                    }
                }
                if canDelete {
                    Section {
                        Button(L10n.NativeHome.Calendar.deleteEvent, role: .destructive) {
                            isConfirmingDelete = true
                        }
                        .confirmationDialog(
                            event.isRecurring
                                ? L10n.NativeHome.Calendar.recurringDeletePrompt
                                : L10n.NativeHome.Calendar.deletePrompt,
                            isPresented: $isConfirmingDelete,
                            titleVisibility: .visible
                        ) {
                            if event.isRecurring {
                                Button(L10n.NativeHome.Calendar.thisEvent, role: .destructive) {
                                    delete(range: .thisEvent)
                                }
                                Button(L10n.NativeHome.Calendar.thisAndFuture, role: .destructive) {
                                    delete(range: .thisAndFuture)
                                }
                            } else {
                                Button(L10n.NativeHome.Calendar.deleteEvent, role: .destructive) {
                                    delete(range: nil)
                                }
                            }
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton {
                        dismiss()
                    }
                }
                if canEdit {
                    ToolbarItem(placement: .primaryAction) {
                        Button(L10n.NativeHome.Calendar.editEvent, action: onEdit)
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

    private func delete(range: CalendarRecurrenceRange?) {
        guard let uid = event.uid else {
            return
        }
        Task {
            error = await context.changeCalendarEvent(.delete(
                entityId: event.entityId,
                uid: uid,
                recurrenceId: event.recurrenceId,
                range: event.isRecurring ? range : nil
            ))
            if error == nil {
                dismiss()
            }
        }
    }
}

#Preview {
    NativeCalendarEventDetail(
        event: CalendarEvent(
            entityId: "calendar.home",
            uid: "1",
            summary: "Dentist",
            start: Date(),
            end: Date(),
            rrule: "FREQ=WEEKLY",
            description: "Bring the **card**.",
            location: "Main St"
        ),
        source: CalendarSource(entityId: "calendar.home", name: "Home", colorIndex: 1, features: 7),
        color: .blue,
        time: "09:00 – 10:00",
        onEdit: {}
    )
    .environmentObject(DashboardPreviewFixtures.context)
}
