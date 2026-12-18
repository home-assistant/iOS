import HADashboardUI
import Shared
import SwiftUI

/// The top of the history and logbook pages: the stretch of time and the entities shown, and the
/// picker that adds one.
struct NativeHistoryFilters: View {
    @Binding var entityIds: [String]
    @Binding var interval: DateInterval
    let context: DashboardContext
    @State private var isPicking = false

    var body: some View {
        let presenter = context.presenter
        HAHistoryFilterCard(
            label: intervalText,
            ranges: HistoryRange.allCases.map { HAToggleButton(id: $0.rawValue, label: $0.title) },
            chips: entityIds.map { entityId in
                let entity = context.states.entity(entityId)
                return HAHistoryFilterCard.Chip(
                    id: entityId,
                    name: entity.map { presenter.name(entityId: entityId, entity: $0) } ?? entityId,
                    icon: presenter.icon(entityId: entityId, entity: entity)
                )
            },
            addTitle: L10n.NativeHome.History.addEntity,
            onSelectRange: { id in
                if let range = HistoryRange(rawValue: id) {
                    interval = range.interval(now: Date(), calendar: calendar)
                }
            },
            onPrevious: {
                interval = DateInterval(start: interval.start - interval.duration, duration: interval.duration)
            },
            onNext: { interval = DateInterval(start: interval.end, duration: interval.duration) },
            onAdd: { isPicking = true },
            onRemove: { id in entityIds.removeAll { $0 == id } }
        )
        .sheet(isPresented: $isPicking) {
            NativeEntityPicker(context: context, excluded: Set(entityIds)) { entityIds.append($0) }
        }
    }

    private var calendar: Calendar {
        var calendar = Calendar.current
        calendar.timeZone = context.presenter.timeZone
        return calendar
    }

    /// The stretch in the home's time zone and the user's language: "18 Dec 2026, 09:00 – 12:00".
    private var intervalText: String {
        let formatter = DateIntervalFormatter()
        formatter.locale = context.presenter.language
        formatter.timeZone = context.presenter.timeZone
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: interval) ?? ""
    }
}

#Preview {
    NativeHistoryFilters(
        entityIds: .constant(["light.kitchen"]),
        interval: .constant(DateInterval(start: Date().addingTimeInterval(-3600), duration: 3 * 3600)),
        context: NativeHomeViewModel(server: ServerFixture.standard).context
    )
    .padding()
}
