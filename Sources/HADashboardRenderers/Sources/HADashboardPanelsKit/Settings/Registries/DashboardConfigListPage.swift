import HADashboardUIKit
import SwiftUI

/// A page of the settings that lists one registry read from the server: a spinner while it is
/// read, what failed when it could not be, and the list, read again when pulled down.
struct DashboardConfigListPage<Host: DashboardPanelsHost, Item, Content: View>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @ObservedObject var host: Host
    let title: String
    let request: ConfigServerRequest
    let read: (HADashboardValue) -> Item
    @ViewBuilder let content: (Item) -> Content
    @State private var item: Item?
    @State private var hasFailed = false

    var body: some View {
        Group {
            if let item {
                HAInsetList {
                    content(item)
                }
                .refreshable {
                    await load()
                }
            } else if hasFailed {
                HAEmptyStateView(icon: .alertCircleOutlineIcon, description: strings.config.loadFailed) {}
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.large)
        .task(id: request) {
            await load()
        }
    }

    private func load() async {
        let loaded = await host.config(request, read)
        hasFailed = loaded == nil
        item = loaded ?? item
    }
}

#Preview {
    NavigationStack {
        DashboardConfigListPage(
            host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
            title: "Labels",
            request: .labels,
            read: ConfigLabel.list(from:)
        ) { labels in
            ForEach(labels) { label in
                Text(label.name)
            }
        }
    }
}
