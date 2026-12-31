#if os(tvOS)
import HAKit
import SwiftUI

/// The `timer-list` card: the timers of a list counting down, each with a minute to add, pause and
/// cancel, and a button to start another.
struct TVTimerListCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @ObservedObject private var entity: DashboardEntityObservable
    @State private var timers: [TimerListTimer]?
    @State private var isAdding = false

    private let card: HADashboardTimerListCard

    init(card: HADashboardTimerListCard, entity: DashboardEntityObservable) {
        self.card = card
        self.entity = entity
    }

    private var entityId: String {
        card.entity ?? ""
    }

    var body: some View {
        if let list = entity.entity {
            let isUnavailable = list.state == Domain.State.unavailable.rawValue
            let features = (list.attributes.dictionary["supported_features"] as? NSNumber)?.intValue ?? 0
            VStack(alignment: .leading, spacing: 20) {
                if let title = card.title, !title.isEmpty {
                    TVCardText(text: title)
                        .font(.system(size: 31, weight: .semibold))
                }
                TimelineView(.periodic(from: .now, by: 1)) { timeline in
                    rows(features: features, isUnavailable: isUnavailable, now: timeline.date)
                }
                if card.hidesCreate != true, TimerListFeature.createTimer.isSupported(by: features), !isUnavailable {
                    TVPill(title: context.strings.timerList.addTimer, icon: .plusIcon) { isAdding = true }
                }
            }
            .padding(28)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background { TVCardBackground() }
            .focusSection()
            // The server refuses to follow an unavailable list, and drops one that is reloaded.
            .task(id: isUnavailable ? "" : entityId) {
                timers = nil
                guard !isUnavailable else {
                    return
                }
                for await values in context.timerListTimers(entityId) {
                    timers = values.compactMap(TimerListTimer.init(value:))
                }
            }
            .fullScreenCover(isPresented: $isAdding) {
                TVTimerPresetsView { minutes in
                    call(.createTimer, ["duration": .object(["minutes": .number(Double(minutes))])])
                }
                .environmentObject(context)
                .environment(\.dashboardTheme, theme)
            }
        } else {
            TVMessageCardView(title: entityId, message: context.strings.entityNotFound)
        }
    }

    @ViewBuilder
    private func rows(features: Int, isUnavailable: Bool, now: Date) -> some View {
        let shown = TimerListTimer.shown(timers ?? [], now: now)
        if isUnavailable || (timers != nil && shown.isEmpty) {
            TVCardText(
                text: isUnavailable ? context.strings.timerList.unavailable : context.strings.timerList.noTimers,
                isSecondary: true
            )
            .font(.system(size: 27))
        }
        VStack(alignment: .leading, spacing: 26) {
            ForEach(shown) { timer in
                TVTimerRow(timer: timer, features: features, now: now, call: call)
            }
        }
    }

    private func call(_ service: TimerListService, _ data: [String: HADashboardValue]) {
        context.perform(.performAction(service.call(entityId: entityId, data: data)))
    }
}

#Preview {
    TVTimerListCardView(
        card: HADashboardTimerListCard(value: ["entity": "timer_list.kitchen"]),
        entity: TVDashboardPreviewFixtures.context.states.observable(for: "timer_list.kitchen")
    )
    .padding(80)
    .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
