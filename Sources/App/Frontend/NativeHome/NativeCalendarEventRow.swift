import HADashboardUI
import Shared
import SwiftUI

/// An event of the day picked, as the system's calendar lists one: its calendar's colour, what
/// it is, when, and where. A tentative event is drawn fainter.
struct NativeCalendarEventRow: View {
    let event: CalendarEvent
    let color: Color
    /// "All day" or "09:00 – 10:00".
    let time: String

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            Capsule()
                .fill(color)
                .frame(width: DesignSystem.Spaces.half)
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.micro) {
                Text(event.summary)
                    .font(.body.weight(.medium))
                    .foregroundStyle(Color(uiColor: .label))
                Text(time)
                    .font(.subheadline)
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
                if let location = event.location {
                    Label(location, systemSymbol: .mappin)
                        .font(.subheadline)
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                        .lineLimit(1)
                }
            }
            Spacer(minLength: .zero)
        }
        // A little more than the row's own inset, as the system's calendar spaces its events.
        .padding(.vertical, DesignSystem.Spaces.half)
        .opacity(event.status == .tentative ? 0.6 : 1)
        .fixedSize(horizontal: false, vertical: true)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    List {
        NativeCalendarEventRow(
            event: CalendarEvent(
                entityId: "calendar.home",
                summary: "Dentist",
                start: Date(),
                end: Date(),
                location: "Main St"
            ),
            color: .blue,
            time: "09:00 – 10:00"
        )
    }
}
