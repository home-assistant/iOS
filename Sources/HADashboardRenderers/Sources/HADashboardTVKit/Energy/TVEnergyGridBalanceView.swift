#if os(tvOS)
import SwiftUI

/// The `energy-grid-balance` card: what went back to the grid on the left of the middle, and what was taken
/// from it on the right.
struct TVEnergyGridBalanceView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme

    let card: HADashboardEnergyCard
    let data: TVEnergyData
    let writer: TVEnergyWriter

    private static let barHeight: CGFloat = 44

    var body: some View {
        let balance = EnergyGridBalance(preferences: context.energyPreferences, changes: data.changes)
        let words = writer.strings
        let net = writer.amount(abs(balance.net), unit: "kWh")
        TVPanel {
            VStack(spacing: 14) {
                if let title = card.options.title, !title.isEmpty {
                    TVCardText(text: title)
                        .font(.system(size: 31, weight: .semibold))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                HStack(spacing: 0) {
                    TVCardText(text: words.returnedToGrid, isSecondary: true)
                    Spacer()
                    TVCardText(text: words.used, isSecondary: true)
                }
                .font(.system(size: 25))
                bars(balance)
                HStack(spacing: 0) {
                    TVCardText(text: writer.amount(balance.exported, unit: "kWh"))
                    Spacer()
                    TVCardText(text: writer.amount(balance.imported, unit: "kWh"))
                }
                .font(.system(size: 29, weight: .semibold))
                TVCardText(
                    text: balance.isNetImport ? words.netImport(net) : words.netExport(net),
                    isSecondary: true
                )
                .font(.system(size: 26))
            }
        }
    }

    private func bars(_ balance: EnergyGridBalance) -> some View {
        GeometryReader { geometry in
            let half = geometry.size.width / 2 - 4
            ZStack {
                HStack(spacing: 8) {
                    bar(.gridReturn, corners: .leading)
                        .frame(width: half * balance.exportedShare)
                        .frame(width: half, alignment: .trailing)
                    bar(.gridConsumption, corners: .trailing)
                        .frame(width: half * balance.importedShare)
                        .frame(width: half, alignment: .leading)
                }
                .frame(height: Self.barHeight)
                Rectangle()
                    .fill(theme.color(.primaryText))
                    .frame(width: 4)
            }
        }
        .frame(height: Self.barHeight + 24)
    }

    private func bar(_ category: EnergySourcesTableCategory, corners: HorizontalEdge) -> some View {
        UnevenRoundedRectangle(
            topLeadingRadius: corners == .leading ? 8 : 0,
            bottomLeadingRadius: corners == .leading ? 8 : 0,
            bottomTrailingRadius: corners == .trailing ? 8 : 0,
            topTrailingRadius: corners == .trailing ? 8 : 0,
            style: .continuous
        )
        .fill(theme.color(category))
    }
}
#endif
