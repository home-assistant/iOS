import SwiftUI

/// The `date-set` feature: a button that opens a calendar on the entity's day, and sets the one
/// picked. The app's side of the frontend's `hui-date-set-card-feature`, whose calendar is
/// `ha-dialog-date-picker`: here the platform's, with the same Today, Cancel and OK.
struct DashboardDateSetFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.calendar) private var calendar
    @ObservedObject private var entity: DashboardEntityObservable
    @State private var isPicking = false
    @State private var picked = Date()

    init(entity: DashboardEntityObservable) {
        self.entity = entity
    }

    var body: some View {
        if let state = entity.entity, DateSetFeature.supports(state) {
            let date: (DateTimeEntityValue.Day) -> Date? = { day in
                calendar.date(from: DateComponents(year: day.year, month: day.month, day: day.day))
            }
            let earliest = date(DateSetFeature.earliestDay) ?? .distantPast
            HAControlButtonGroup(thickness: DashboardCardFeaturesView.height) {
                HAControlButton(
                    title: context.strings.dateSetSetDate,
                    isDisabled: DateSetFeature.isDisabled(state)
                ) {
                    picked = DateSetFeature.day(of: state, calendar: calendar).flatMap(date) ?? Date()
                    isPicking = true
                }
                .popover(isPresented: $isPicking) {
                    NavigationStack {
                        DatePicker(
                            context.strings.dateSetPickerTitle,
                            selection: $picked,
                            in: earliest...,
                            displayedComponents: .date
                        )
                        .datePickerStyle(.graphical)
                        .labelsHidden()
                        .padding(.horizontal)
                        .navigationTitle(context.strings.dateSetPickerTitle)
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                Button(context.strings.cancel) {
                                    isPicking = false
                                }
                            }
                            ToolbarItem(placement: .confirmationAction) {
                                Button(context.strings.ok) {
                                    isPicking = false
                                    let parts = calendar.dateComponents([.year, .month, .day], from: picked)
                                    let day = DateTimeEntityValue.Day(
                                        year: parts.year ?? 1970,
                                        month: parts.month ?? 1,
                                        day: parts.day ?? 1
                                    )
                                    guard let request = DateSetFeature.request(day, for: state, calendar: calendar) else {
                                        return
                                    }
                                    context.callService(
                                        domain: Domain(rawValue: state.domain) ?? .date,
                                        service: request.service,
                                        entityId: state.entityId,
                                        data: request.data
                                    )
                                }
                            }
                            ToolbarItem(placement: .bottomBar) {
                                Button(context.strings.dateSetToday) {
                                    picked = Date()
                                }
                            }
                        }
                    }
                    .frame(minWidth: 320, minHeight: 460)
                    .haSystemText()
                }
            }
        }
    }
}

#Preview {
    DashboardDateSetFeatureView(
        entity: DashboardEntityObservable(
            entityId: "date.trip",
            entity: DashboardPreviewFixtures.entity("date.trip", "2026-12-24", ["friendly_name": "Trip"])
        )
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
