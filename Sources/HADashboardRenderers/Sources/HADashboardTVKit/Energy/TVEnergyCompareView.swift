#if os(tvOS)
import SwiftUI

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

#Preview {
    TVEnergyCompareView(collection: TVEnergyCollection(timeZone: .gmt))
        .padding(80)
        .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
