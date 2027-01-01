import HADashboardUIKit
import SwiftUI

/// A card of the energy configuration as a section of the page's list (`ha-energy-grid-settings`
/// and its siblings): what the card is about, what the server finds wrong with its items, the
/// items, each leading to its editor, and the button that adds one.
struct DashboardEnergyConfigCard<Host: DashboardDashboardsHost>: View {
    @Environment(\.dashboardsStrings) private var allStrings
    @ObservedObject var model: DashboardEnergyConfigModel<Host>
    let group: EnergyConfigGroup
    let items: [EnergyConfigItem]
    /// The item asked about before it is removed.
    @Binding var removing: EnergyConfigItem?
    /// What the page says when the server refused.
    @Binding var notice: DashboardsNotice?

    private var strings: DashboardsEnergyStrings {
        allStrings.energy
    }

    var body: some View {
        let words = strings.card(group)
        Section {
            ForEach(items.flatMap { model.validation.issues(of: $0) }) { issue in
                DashboardEnergyConfigIssueView(issue: issue)
                    .listRowInsets(EdgeInsets())
            }
            ForEach(items) { item in
                NavigationLink {
                    DashboardEnergyConfigEditorPage(model: model, group: group, item: item)
                } label: {
                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(model.name(of: item))
                            if let detail = detail(of: item) {
                                Text(detail)
                                    .haFont(.footnote)
                                    .haTextStyle(.secondary)
                            }
                        }
                    } icon: {
                        MaterialDesignIconsImage(icon: icon, size: 24)
                            .haTextStyle(.secondary)
                    }
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                    if model.isAdmin {
                        // A destructive role would take the row away before the question is answered.
                        Button(allStrings.common.delete) {
                            removing = item
                        }
                        .tint(.red)
                        .accessibilityLabel(words.delete)
                    }
                }
                .modifier(DashboardEnergyConfigRemoval(
                    model: model,
                    item: item,
                    removing: $removing,
                    notice: $notice
                ))
            }
            if model.isAdmin {
                NavigationLink {
                    DashboardEnergyConfigEditorPage(model: model, group: group, item: nil)
                } label: {
                    Label(words.add, systemSymbol: .plus)
                }
            }
        } header: {
            Text(words.title)
        } footer: {
            Text(words.sub)
        }
    }

    /// Under a fixed cost's name, what it costs and how often.
    private func detail(of item: EnergyConfigItem) -> String? {
        guard group.kind == .fixedCost else {
            return item.name == nil ? nil : item.labelStatistic
        }
        let period = EnergyFixedCostPeriod(serverValue: item.value["period"]?.stringValue)
        guard period != .unknown else {
            return nil
        }
        let amount = item.value["number_amount"]?.doubleValue.map { $0.formatted() }
            ?? item.value["entity_amount"]?.stringValue ?? ""
        return strings.text("fixed_costs.amount_per_period.\(period.rawValue)", ["amount": amount])
    }

    private var icon: MaterialDesignIcons {
        switch group.kind {
        case .grid: .transmissionTowerIcon
        case .solar: .solarPowerIcon
        case .home: .homeIcon
        case .battery: .batteryIcon
        case .gas: .fireIcon
        case .water: .waterIcon
        case .heat: .radiatorIcon
        case .fixedCost: .cashIcon
        case .device, .unknown: .devicesIcon
        }
    }
}
