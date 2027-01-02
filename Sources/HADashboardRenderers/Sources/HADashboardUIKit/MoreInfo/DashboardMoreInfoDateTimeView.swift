import HAKit
import SwiftUI

/// The details of a date, a time, or both: the entity's row over the fields that set it. The
/// app's side of the frontend's `more-info-date`, `more-info-time`, `more-info-datetime` and
/// `more-info-input_datetime`, under the `state-card-display` they all have.
struct DashboardMoreInfoDateTimeView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.calendar) private var calendar

    let entity: HAEntity
    let now: Date

    /// How wide the frontend's date field is when it has the row to itself.
    private static let dateFieldWidth: CGFloat = 228

    var body: some View {
        let value = DateTimeEntityValue(
            domain: Domain(rawValue: entity.domain) ?? .date,
            state: entity.state,
            attributes: entity.attributes.dictionary,
            calendar: calendar
        )
        let usesAmPm = context.presenter.usesAmPm
        let isUnavailable = entity.state == Domain.State.unavailable.rawValue
        // A helper keeps its fields while unavailable, greyed out (`more-info-input_datetime`); a
        // date, time or date and time entity has none then.
        let showsFields = !isUnavailable || entity.domain == Domain.inputDatetime.rawValue
        VStack(alignment: .trailing, spacing: DesignSystem.Spaces.two) {
            DashboardMoreInfoStateView(entity: entity, now: now)
            if let value, showsFields {
                HStack(spacing: DesignSystem.Spaces.half) {
                    if value.hasDay {
                        HADateInput(
                            value: Binding(
                                get: {
                                    value.day.flatMap {
                                        calendar.date(from: DateComponents(year: $0.year, month: $0.month, day: $0.day))
                                    }
                                },
                                set: { date in
                                    guard let date else { return }
                                    let parts = calendar.dateComponents([.year, .month, .day], from: date)
                                    var changed = value
                                    changed.day = .init(
                                        year: parts.year ?? 1970,
                                        month: parts.month ?? 1,
                                        day: parts.day ?? 1
                                    )
                                    send(changed, replacing: value)
                                }
                            ),
                            displayText: context.presenter.numericDateText
                        )
                        .frame(width: value.hasTime ? nil : Self.dateFieldWidth)
                    }
                    if value.hasTime {
                        HATimeInput(
                            value: Binding(
                                get: { (value.time ?? TimeOfDay(hour: 0, minute: 0)).components(twelveHour: usesAmPm) },
                                set: { components in
                                    var changed = value
                                    changed.time = TimeOfDay(components, twelveHour: usesAmPm)
                                    send(changed, replacing: value)
                                }
                            ),
                            format: usesAmPm ? .twelve : .twentyFour
                        )
                        .fixedSize()
                    }
                }
                .disabled(isUnavailable)
            }
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
    }

    private func send(_ value: DateTimeEntityValue, replacing current: DateTimeEntityValue) {
        guard value != current, let request = value.request(calendar: calendar) else { return }
        context.callService(
            domain: value.domain,
            service: request.service,
            entityId: entity.entityId,
            data: request.data.mapValues { .string($0) }
        )
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.entity("datetime.alarm", "2026-12-17T07:30:00+00:00", [
        "friendly_name": "Alarm",
    ]) {
        DashboardMoreInfoDateTimeView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
