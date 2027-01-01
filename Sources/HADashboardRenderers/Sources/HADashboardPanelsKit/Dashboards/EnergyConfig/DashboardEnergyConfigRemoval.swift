import HADashboardUIKit
import SwiftUI

/// Asks before an item of the energy configuration is removed, as the frontend does (a source and
/// a device with "Are you sure you want to remove this source?", a fixed cost by its name), then
/// removes it, and says so when the server refused. It goes on the item's own row or button, which
/// the question points at.
struct DashboardEnergyConfigRemoval<Host: DashboardDashboardsHost>: ViewModifier {
    @Environment(\.dashboardsStrings) private var allStrings
    @ObservedObject var model: DashboardEnergyConfigModel<Host>
    let item: EnergyConfigItem
    /// The item asked about, of all the page has.
    @Binding var removing: EnergyConfigItem?
    /// What the page says when the server refused.
    @Binding var notice: DashboardsNotice?
    /// What to do once the item is gone.
    var onRemoved: () -> Void = {}

    private var strings: DashboardsEnergyStrings {
        allStrings.energy
    }

    func body(content: Content) -> some View {
        content
            .confirmationDialog(
                title,
                isPresented: .asking($removing, about: item),
                titleVisibility: .visible
            ) {
                Button(allStrings.common.delete, role: .destructive) {
                    Task {
                        if let error = await model.remove(item) {
                            notice = DashboardsNotice(
                                title: strings.saveFailed(error.message ?? allStrings.common.unknownError),
                                text: ""
                            )
                        } else {
                            onRemoved()
                        }
                    }
                }
                Button(allStrings.common.cancel, role: .cancel) {}
            } message: {
                if item.group.kind == .fixedCost {
                    Text(strings.text("fixed_costs.delete_confirm_text", ["name": model.name(of: item)]))
                }
            }
    }

    private var title: String {
        item.group.kind == .fixedCost
            ? strings.text("fixed_costs.delete_confirm_title")
            : strings.text("delete_source")
    }
}
