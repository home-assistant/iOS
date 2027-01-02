#if os(tvOS)
import SwiftUI

/// The `date` card: today's date, as a page of a calendar, or written as the card asks.
struct TVDateCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme

    let card: HADashboardDateCard

    var body: some View {
        TVPanel {
            TimelineView(.everyMinute) { timeline in
                VStack(spacing: 6) {
                    if let title = card.title, !title.isEmpty {
                        TVCardText(text: title, isSecondary: true)
                            .font(.system(size: 25))
                    }
                    if card.dateFormat == nil {
                        page(timeline.date)
                    } else {
                        TVCardText(text: DateCardText.text(
                            of: timeline.date,
                            format: card.dateFormat,
                            locale: context.presenter.language,
                            timeZone: timeZone
                        ))
                        .font(.system(size: size, weight: .semibold))
                        .multilineTextAlignment(.center)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
    }

    @ViewBuilder
    private func page(_ date: Date) -> some View {
        Text(text(date, template: "EEEE"))
            .font(.system(size: 29, weight: .semibold))
            .foregroundStyle(theme.color(.error))
        TVCardText(text: text(date, template: "d"))
            .font(.system(size: 130, weight: .semibold))
            .frame(height: 140)
        TVCardText(text: text(date, template: "MMMMy"))
            .font(.system(size: 29))
    }

    private var size: CGFloat {
        switch card.dateSize {
        case .large: 64
        case .medium: 48
        case .small, .unknown, nil: 36
        }
    }

    private var timeZone: TimeZone {
        card.timeZone.flatMap(TimeZone.init(identifier:)) ?? context.presenter.timeZone
    }

    private func text(_ date: Date, template: String) -> String {
        let formatter = DateFormatter()
        formatter.locale = context.presenter.language
        formatter.timeZone = timeZone
        formatter.setLocalizedDateFormatFromTemplate(template)
        return formatter.string(from: date)
    }
}

#Preview {
    TVDateCardView(card: HADashboardDateCard(value: [:]))
        .frame(width: 420)
        .padding(80)
        .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
