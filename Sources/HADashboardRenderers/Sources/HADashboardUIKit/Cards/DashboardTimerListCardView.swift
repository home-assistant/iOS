import HAKit
import SwiftUI

/// The `timer-list` card: the timers of a timer list, counting down, with a minute to add, pause and
/// cancel on each and a button to add one. The app's side of the frontend's `hui-timer-list-card`
/// (`ha-timer-list`). The timers are followed as they change, and counted down every second.
struct DashboardTimerListCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardNow) private var fixedNow
    @ObservedObject private var entity: DashboardEntityObservable
    private let card: HADashboardTimerListCard

    @State private var timers: [TimerListTimer]?
    @State private var isCreating = false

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
            HACard(header: card.title) {
                TimelineView(.periodic(from: .now, by: 1)) { timeline in
                    timerList(list, isUnavailable: isUnavailable, now: fixedNow ?? timeline.date)
                }
                .padding(DesignSystem.Spaces.two)
            }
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
            .sheet(isPresented: $isCreating) {
                DashboardTimerListCreateSheet(entityId: entityId)
                    .haSystemText()
                    .haLeavesPageBackground()
                    .environmentObject(context)
            }
        } else {
            HAMessageCard(header: entityId, message: context.strings.entityNotFound)
        }
    }

    private func timerList(_ list: HAEntity, isUnavailable: Bool, now: Date) -> some View {
        let strings = context.strings.timerList
        let features = (list.attributes.dictionary["supported_features"] as? NSNumber)?.intValue ?? 0
        let call: (TimerListService, [String: HADashboardValue]) -> Void = { service, data in
            context.perform(.performAction(service.call(entityId: entityId, data: data)))
        }
        return HATimerList(
            items: timers.map { timers in
                TimerListTimer.shown(timers, now: now).map { timer in
                    let isPaused = timer.status == .paused
                    let isFinished = timer.status == .finished
                    let name = timer.name ?? durationText(timer.createdDuration)
                    let id: [String: HADashboardValue] = ["timer_id": .string(timer.timerId)]
                    let close: TimerListFeature = isFinished ? .removeTimer : .cancelTimer
                    return HATimerListItem(
                        id: timer.timerId,
                        remaining: TimerListTimer.remainingText(timer.remaining(now: now)),
                        name: isFinished ? strings.finishedName(name) : isPaused ? strings.pausedName(name) : name,
                        fraction: timer.fraction(now: now),
                        state: isFinished ? .finished : isPaused ? .paused : .running,
                        onAddMinute: TimerListFeature.addTime.isSupported(by: features) && !isFinished ? {
                            call(.addTime, id.merging(["duration": .object(["minutes": .number(1)])]) { $1 })
                        } : nil,
                        onTogglePause: TimerListFeature.pauseTimer.isSupported(by: features) && !isFinished ? {
                            call(isPaused ? .unpauseTimer : .pauseTimer, id)
                        } : nil,
                        onClose: close.isSupported(by: features) ? {
                            call(isFinished ? .removeTimer : .cancelTimer, id)
                        } : nil
                    )
                }
            },
            emptyText: isUnavailable ? strings.unavailable : strings.noTimers,
            labels: HATimerListLabels(
                addTimer: strings.addTimer,
                addMinute: strings.addMinute,
                addMinuteShort: strings.addMinuteShort,
                pause: strings.pause,
                resume: strings.resume,
                cancel: strings.cancel,
                remove: strings.remove
            ),
            isDisabled: isUnavailable,
            onCreate: card.hidesCreate != true && TimerListFeature.createTimer.isSupported(by: features)
                ? { isCreating = true }
                : nil
        )
    }

    /// A timer with no name is called by how long it was set for: "10 minutes".
    private func durationText(_ seconds: Double) -> String {
        let formatter = DateComponentsFormatter()
        formatter.unitsStyle = .full
        formatter.allowedUnits = [.hour, .minute, .second]
        var calendar = Calendar.current
        calendar.locale = context.presenter.language
        formatter.calendar = calendar
        return formatter.string(from: seconds) ?? TimerListTimer.remainingText(seconds)
    }
}

#Preview {
    DashboardCardView(card: DashboardPreviewFixtures.card(yaml: "type: timer-list\nentity: timer_list.kitchen"))
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
}
