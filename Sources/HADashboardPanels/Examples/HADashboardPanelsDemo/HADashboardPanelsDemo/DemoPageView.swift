import HADashboardPanels
import HADashboardUI
import SFSafeSymbols
import SwiftUI

/// One page, as the app would show it, on the fixture host, with a button in its bar that closes
/// it.
struct DemoPageView: View {
    let page: DemoPage
    @ObservedObject var host: DashboardPanelsPreviewHost
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        content
            .environmentObject(host.context)
    }

    @ViewBuilder
    private var content: some View {
        switch page {
        case .calendar:
            DashboardCalendarPage(host: host, title: page.title) { closeItem } menuItems: { menuItem }
        case .todo:
            DashboardTodoPage(host: host, address: "/todo", title: page.title) { closeItem } menuItems: { menuItem }
        case .energy:
            DashboardEnergyPage(host: host, title: page.title) { closeItem } menuItems: { menuItem }
        case .history:
            DashboardHistoryPage(
                host: host,
                address: DashboardPanelsPreviewFixtures.historyAddress,
                title: page.title
            ) { closeItem } menuItems: { menuItem }
        case .logbook:
            DashboardLogbookPage(
                host: host,
                address: DashboardPanelsPreviewFixtures.logbookAddress,
                title: page.title
            ) { closeItem } menuItems: { menuItem }
        case .map:
            DashboardMapPage(host: host, title: page.title) { closeItem } menuItems: { menuItem }
        case .media:
            DashboardMediaBrowserPage(host: host, address: "/media-browser/browser", title: page.title) {
                closeItem
            } menuItems: {
                menuItem
            }
        case .profile:
            DashboardProfilePage(host: host, address: "/profile/general", title: page.title) {
                closeItem
            } menuItems: {
                menuItem
            }
        case .updates:
            settings { DashboardUpdatesPage(host: host) }
        case .repairs:
            settings { DashboardRepairsPage(host: host) }
        case .discoveredDevices:
            settings { DashboardDiscoveredDevicesPage(host: host) }
        }
    }

    /// A settings page, pushed onto a stack of its own as the app's settings push it.
    private func settings(@ViewBuilder _ page: () -> some View) -> some View {
        NavigationStack {
            page()
                .toolbar { closeItem }
        }
    }

    @ToolbarContentBuilder
    private var closeItem: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button {
                dismiss()
            } label: {
                Label("Close", systemSymbol: .xmark)
            }
        }
    }

    /// Where the app puts its own menu: here, what the pages said has no native version yet.
    @ToolbarContentBuilder
    private var menuItem: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Menu {
                if host.unavailable.isEmpty {
                    Text("Nothing asked for yet")
                }
                ForEach(Array(host.unavailable.enumerated()), id: \.offset) { _, name in
                    Text(name)
                }
            } label: {
                Label("Asked for", systemSymbol: .ellipsisCircle)
            }
        }
    }
}

#Preview {
    DemoPageView(page: .todo, host: DashboardPanelsPreviewHost())
}
