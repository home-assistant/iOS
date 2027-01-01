#if os(tvOS)
import SwiftUI

/// The `energy-date-selection` card: the period every energy card of its collection shows, as a row of
/// buttons.
struct TVEnergyPeriodView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.tvDashboardStrings) private var strings
    @ObservedObject var collection: TVEnergyCollection

    let options: HADashboardEnergyCardOptions

    var body: some View {
        // Two rows where the words are too long for one.
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 18) {
                lengths
                Spacer(minLength: 24)
                moves
                Spacer(minLength: 24)
                switches
            }
            VStack(spacing: 24) {
                HStack(spacing: 18) {
                    lengths
                    Spacer(minLength: 24)
                    moves
                }
                HStack(spacing: 18) {
                    Spacer(minLength: 0)
                    switches
                }
            }
        }
        .frame(minHeight: 76)
        .onPage()
        .focusSection()
    }

    private var lengths: some View {
        ForEach(EnergyPeriod.allCases, id: \.self) { length in
            TVPill(title: title(length), isSelected: collection.length == length) {
                collection.show(length)
            }
        }
    }

    @ViewBuilder private var moves: some View {
        TVPill(title: "", icon: .chevronLeftIcon, accessibilityLabel: strings.energy.previous) {
            collection.move(forward: false)
        }
        VStack(spacing: 2) {
            TVCardText(text: collection.range.title(presenter: context.presenter, calendar: collection.calendar))
                .font(.system(size: 33, weight: .semibold))
            if let years = collection.range.years(calendar: collection.calendar) {
                TVCardText(text: years, isSecondary: true)
                    .font(.system(size: 23))
            }
        }
        .lineLimit(1)
        // The buttons beside it stay where they are as the date changes.
        .frame(width: 270)
        .minimumScaleFactor(0.7)
        .accessibilityElement(children: .combine)
        TVPill(title: "", icon: .chevronRightIcon, accessibilityLabel: strings.energy.next) {
            collection.move(forward: true)
        }
        TVPill(title: strings.energy.now) {
            collection.show(collection.range.containingNow(calendar: collection.calendar))
        }
    }

    @ViewBuilder private var switches: some View {
        if options.disablesCompare != true {
            TVPill(title: strings.energy.compare, icon: .compareHorizontalIcon, isSelected: collection.isComparing) {
                collection.isComparing.toggle()
            }
        }
        if options.showsCombineSources == true, context.energyPreferences.hasCombinableSources() {
            TVPill(title: strings.energy.combineSources, isSelected: collection.combinesSources == true) {
                collection.combinesSources = collection.combinesSources != true
            }
        }
    }

    private func title(_ length: EnergyPeriod) -> String {
        switch length {
        case .day: strings.energy.day
        case .week: strings.energy.week
        case .month: strings.energy.month
        case .year: strings.energy.year
        }
    }
}

/// The `energy-compare` card: which two periods the cards compare, while they do.
struct TVEnergyCompareView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @Environment(\.tvDashboardStrings) private var strings
    @ObservedObject var collection: TVEnergyCollection

    var body: some View {
        let calendar = collection.calendar
        let compared = collection.range.compareRange(.previous, calendar: calendar)
        TVPanel {
            HStack(spacing: 18) {
                MaterialIcon(icon: .informationOutlineIcon, size: 36)
                    .foregroundStyle(theme.color(.primary))
                TVCardText(text: strings.energy.compareInfo(
                    collection.range.title(presenter: context.presenter, calendar: calendar),
                    compared.title(presenter: context.presenter, calendar: calendar)
                ))
                .font(.system(size: 27))
            }
        }
    }
}

extension EnergyDateRange {
    /// `_simpleRange`: "Thu, Dec 18", "December 2026", "Oct – Dec", "2026", "Dec 11 – Dec 18".
    @MainActor
    func title(presenter: DashboardEntityPresenter, calendar: Calendar) -> String {
        func format(_ date: Date, _ template: String) -> String {
            let formatter = DateFormatter()
            formatter.locale = presenter.language
            formatter.timeZone = calendar.timeZone
            formatter.setLocalizedDateFormatFromTemplate(template)
            return formatter.string(from: date)
        }
        return switch kind(calendar: calendar) {
        case .day: format(start, "EEEMMMd")
        case .month: format(start, "MMMM")
        case .year: format(start, "y")
        case .quarter, .twelveMonths, .months: "\(format(start, "MMM")) – \(format(end, "MMM"))"
        case .other: "\(format(start, "MMMd")) – \(format(end, "MMMd"))"
        }
    }

    /// The years under the title, when they are not this one's.
    func years(calendar: Calendar) -> String? {
        subtitleYears(calendar: calendar)
            .map { years in years.end.map { "\(years.start) – \($0)" } ?? "\(years.start)" }
    }
}
#endif
