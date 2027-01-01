#if os(tvOS)
import SwiftUI

/// One timer: what is left of it, in a ring and in figures, and what can be done to it.
struct TVTimerRow: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme

    let timer: TimerListTimer
    /// The list's `supported_features`.
    let features: Int
    let now: Date
    let call: (TimerListService, [String: HADashboardValue]) -> Void

    private static let ringSize: CGFloat = 104

    var body: some View {
        HStack(spacing: 20) {
            ring
            VStack(alignment: .leading, spacing: 2) {
                TVCardText(text: name, isSecondary: true)
                    .font(.system(size: 25))
                TVCardText(text: TimerListTimer.remainingText(timer.remaining(now: now)))
                    .font(.system(size: 50, weight: .semibold).monospacedDigit())
                    .contentTransition(.numericText(countsDown: true))
            }
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .layoutPriority(1)
            .accessibilityElement(children: .combine)
            Spacer(minLength: 0)
            buttons
        }
    }

    private var ring: some View {
        ZStack {
            Circle()
                .stroke(color.opacity(0.22), lineWidth: 11)
            Circle()
                .trim(from: 0, to: timer.fraction(now: now))
                .stroke(color, style: StrokeStyle(lineWidth: 11, lineCap: .round))
                .rotationEffect(.degrees(-90))
            MaterialIcon(icon: timer.status == .finished ? .bellRingOutlineIcon : .timerOutlineIcon, size: 42)
                .foregroundStyle(color)
        }
        .padding(7)
        .frame(width: Self.ringSize, height: Self.ringSize)
        .accessibilityHidden(true)
    }

    private var color: Color {
        switch timer.status {
        case .finished: theme.color(.warning)
        case .paused: theme.color(.secondaryText)
        case .active, .cancelled, .unknown: theme.color(.primary)
        }
    }

    private var buttons: some View {
        let strings = context.strings.timerList
        let id: [String: HADashboardValue] = ["timer_id": .string(timer.timerId)]
        let isPaused = timer.status == .paused
        let isFinished = timer.status == .finished
        return HStack(spacing: 14) {
            if TimerListFeature.addTime.isSupported(by: features), !isFinished {
                TVRoundButton(icon: .numericPositive1Icon, label: strings.addMinute, size: 68, showsLabel: false) {
                    call(.addTime, id.merging(["duration": .object(["minutes": .number(1)])]) { $1 })
                }
            }
            if TimerListFeature.pauseTimer.isSupported(by: features), !isFinished {
                TVRoundButton(
                    icon: isPaused ? .playIcon : .pauseIcon,
                    label: isPaused ? strings.resume : strings.pause,
                    size: 68,
                    showsLabel: false
                ) {
                    call(isPaused ? .unpauseTimer : .pauseTimer, id)
                }
            }
            if (isFinished ? TimerListFeature.removeTimer : .cancelTimer).isSupported(by: features) {
                TVRoundButton(
                    icon: isFinished ? .checkIcon : .closeIcon,
                    label: isFinished ? strings.remove : strings.cancel,
                    size: 68,
                    showsLabel: false
                ) {
                    call(isFinished ? .removeTimer : .cancelTimer, id)
                }
            }
        }
    }

    private var name: String {
        let strings = context.strings.timerList
        let name = timer.name ?? TVDurationText.text(timer.createdDuration, locale: context.presenter.language)
        return switch timer.status {
        case .finished: strings.finishedName(name)
        case .paused: strings.pausedName(name)
        case .active, .cancelled, .unknown: name
        }
    }
}
#endif
