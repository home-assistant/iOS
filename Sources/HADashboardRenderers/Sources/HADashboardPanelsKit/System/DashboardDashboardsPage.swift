import HADashboardUIKit
import SwiftUI

/// The dashboards page of Home Assistant's settings (`ha-config-lovelace-dashboards`), drawn the
/// way the app's settings are: the built-in dashboards the server generates, then the ones users
/// made, each by its icon, title and address, with whether only administrators see it and whether
/// it is in the sidebar. A row opens the dashboard.
public struct DashboardDashboardsPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<[DashboardListItem]>.loading

    public init(host: Host) {
        self.host = host
    }

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    public var body: some View {
        Group {
            switch state {
            case let .loaded(items):
                list(items)
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            }
        }
        .navigationTitle(strings.dashboardsTitle)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    host.presentUnavailable(strings.dashboardsAdd)
                } label: {
                    Label(strings.dashboardsAdd, systemSymbol: .plus)
                }
            }
        }
        .task {
            await load()
        }
    }

    private func list(_ items: [DashboardListItem]) -> some View {
        let builtIn = items.filter(\.isBuiltIn)
        let users = items.filter { !$0.isBuiltIn }
        return HAInsetList {
            if !builtIn.isEmpty {
                Section(strings.dashboardsBuiltIn) {
                    ForEach(builtIn) { item in
                        row(item)
                    }
                }
            }
            if !users.isEmpty {
                Section(strings.dashboardsUserCreated) {
                    ForEach(users) { item in
                        row(item)
                    }
                }
            }
        }
        .refreshable {
            await load()
        }
    }

    private func row(_ item: DashboardListItem) -> some View {
        Button {
            host.context.perform(.navigate(path: "/\(item.urlPath)"))
        } label: {
            HStack {
                Label {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title(of: item))
                            .haTextStyle(.primary)
                        Text(details(of: item))
                            .haFont(.footnote)
                            .haTextStyle(.secondary)
                    }
                } icon: {
                    MaterialDesignIconsImage(
                        icon: MaterialDesignIcons(
                            serversideValueNamed: item.icon ?? "mdi:view-dashboard",
                            fallback: .viewDashboardIcon
                        ),
                        size: 24
                    )
                    .haTextStyle(.secondary)
                }
                Spacer(minLength: 8)
                Image(systemSymbol: .chevronRight)
                    .font(.footnote.weight(.semibold))
                    .haTextStyle(.tertiary)
            }
        }
    }

    private func title(of item: DashboardListItem) -> String {
        if item.isBuiltIn {
            return strings.dashboardsPanelTitles[item.urlPath] ?? item.title ?? item.urlPath
        }
        return item.title ?? item.urlPath
    }

    /// "/lovelace-rooms · YAML · Admin-only · In sidebar"
    private func details(of item: DashboardListItem) -> String {
        var parts = ["/\(item.urlPath)"]
        if item.isYAML {
            parts.append(strings.dashboardsYAML)
        }
        if item.requiresAdmin {
            parts.append(strings.dashboardsAdminOnly)
        }
        if item.showsInSidebar {
            parts.append(strings.dashboardsInSidebar)
        }
        return parts.joined(separator: " · ")
    }

    private func load() async {
        async let dashboards = host.system(.dashboards)
        async let panels = host.system(.panels)
        let (dashboardsResult, panelsResult) = await (dashboards, panels)
        switch dashboardsResult {
        case let .success(value):
            state = .loaded(DashboardListItem.items(dashboards: value, panels: try? panelsResult.get()))
        case let .failure(error):
            if state.value == nil {
                state = .failed(error.message)
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardDashboardsPage(host: DashboardPanelsPreviewHost())
    }
}
