import HADashboardKit
import HADashboardStrategies
import SwiftUI

/// The views the home dashboard strategy generates for a home, and the summary panels it links to.
struct DashboardOutlineView: View {
    let hass: HomeAssistantSnapshot
    let title: String

    var body: some View {
        let resolver = HADashboardStrategyResolver(hass: hass)
        List {
            Section {
                ForEach(resolver.homeDashboard().views) { view in
                    NavigationLink {
                        ViewOutlineView(view: resolver.view(view), hass: hass)
                    } label: {
                        LabeledContent(view.title ?? view.path ?? view.id) {
                            Text(view.strategy?.type ?? "")
                                .font(.caption.monospaced())
                        }
                    }
                }
            } header: {
                Text("Home dashboard")
            } footer: {
                Text("Each view is a strategy of its own, generated when it is opened.")
            }
            Section {
                ForEach(HADashboardStrategyResolver.summaryPanels.sorted(), id: \.self) { panel in
                    if let view = resolver.summaryView(panel: panel) {
                        NavigationLink(panel) {
                            ViewOutlineView(view: view, hass: hass)
                        }
                    }
                }
            } header: {
                Text("Summary panels")
            }
        }
        .navigationTitle(title)
    }
}

#Preview {
    NavigationStack {
        DashboardOutlineView(hass: FixtureHomeID.familyHouse.snapshot(isAdmin: true), title: "Family house")
    }
}
