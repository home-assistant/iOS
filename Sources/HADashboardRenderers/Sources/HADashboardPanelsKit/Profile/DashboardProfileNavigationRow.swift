import HADashboardUIKit
import SwiftUI

/// The row of the profile's first page that leads to one of its other pages: its icon, its name
/// and what is on it, as the settings' rows are drawn.
struct DashboardProfileNavigationRow<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @ObservedObject var model: DashboardProfileModel<Host>
    let subpage: DashboardProfileSubpage

    var body: some View {
        NavigationLink {
            DashboardProfileSubpageView(model: model, subpage: subpage)
        } label: {
            Label {
                VStack(alignment: .leading, spacing: 2) {
                    Text(subpage.title(strings))
                        .haTextStyle(.primary)
                    Text(subpage.description(strings))
                        .haFont(.footnote)
                        .haTextStyle(.secondary)
                }
            } icon: {
                MaterialDesignIconsImage(icon: subpage.icon, size: 24)
            }
            .haThemedFont()
        }
    }
}

#Preview {
    NavigationStack {
        List {
            ForEach(DashboardProfileSubpage.allCases) { subpage in
                DashboardProfileNavigationRow(
                    model: DashboardProfileModel(host: DashboardPanelsPreviewHost()),
                    subpage: subpage
                )
            }
        }
    }
}
