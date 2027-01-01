import HADashboardUIKit
import SwiftUI

/// The dashboards page of Home Assistant's settings (`ha-config-lovelace-dashboards`), with
/// everything its table offers: the built-in dashboards the server generates, then the users',
/// each opening its dashboard; a menu on each row to make it the default, edit it, duplicate it or
/// delete it; a button to add one; and the way to the resources.
///
/// Changing anything asks first where the frontend asks, and is only offered to administrators,
/// who are the only ones the server lets change it.
public struct DashboardsManagementPage<Host: DashboardDashboardsHost>: View {
    @Environment(\.dashboardsStrings) private var allStrings
    @Environment(\.dashboardConfigDestination) private var destination
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<[ManagedDashboard]>.loading
    @State private var panels: HADashboardValue?
    @State private var systemData: HADashboardValue?
    @State private var isAdding = false
    @State private var detail: DashboardDetailRequest?
    @State private var editedPanel: ManagedDashboard?
    @State private var deleting: ManagedDashboard?
    @State private var settingDefault: ManagedDashboard?
    @State private var notice: DashboardsNotice?

    public init(host: Host) {
        self.host = host
    }

    private var strings: DashboardsManagementStrings {
        allStrings.management
    }

    private var isAdmin: Bool {
        host.context.hass.user?.isAdmin == true
    }

    public var body: some View {
        Group {
            switch state {
            case let .loaded(items):
                list(items)
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message ?? strings.loadFailed))
            }
        }
        .navigationTitle(strings.caption)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            if isAdmin {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        isAdding = true
                    } label: {
                        Label(strings.addDashboard, systemSymbol: .plus)
                    }
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    NavigationLink {
                        resourcesPage
                    } label: {
                        Text(strings.resourcesCaption)
                    }
                } label: {
                    Label(allStrings.common.menu, systemSymbol: .ellipsisCircle)
                }
            }
        }
        .task {
            await load()
        }
        .sheet(isPresented: $isAdding) {
            DashboardNewDashboardSheet(mapTitle: strings.strategyMapTitle) { option, options in
                detail = DashboardDetailRequest(
                    option: option,
                    config: option.config(sectionTitle: strings.defaultSectionTitle, options: options),
                    mapTitle: strings.strategyMapTitle
                )
            }
            .modifier(host.surroundings())
        }
        .sheet(item: $detail) { request in
            DashboardDetailSheet(
                host: host,
                request: request,
                taken: ManagedDashboard.takenURLPaths(dashboards: state.value ?? [], panels: panels),
                onDelete: { dashboard in
                    await delete(dashboard)
                },
                onChange: {
                    await load()
                }
            )
            .modifier(host.surroundings())
        }
        .sheet(item: $editedPanel) { dashboard in
            DashboardPanelDetailSheet(host: host, dashboard: dashboard, title: strings.title(of: dashboard)) {
                await load()
            }
            .modifier(host.surroundings())
        }
        .alert(
            strings.setDefaultConfirmTitle,
            isPresented: Binding(get: { settingDefault != nil }, set: { if !$0 { settingDefault = nil } }),
            presenting: settingDefault
        ) { dashboard in
            Button(allStrings.common.ok) {
                Task {
                    await setAsDefault(dashboard)
                }
            }
            Button(allStrings.common.cancel, role: .cancel) {}
        } message: { _ in
            Text(strings.setDefaultConfirmText + "\n\n" + strings.setDefaultConfirmNote)
        }
        .alert(
            notice?.title ?? "",
            isPresented: Binding(get: { notice != nil }, set: { if !$0 { notice = nil } }),
            presenting: notice
        ) { _ in
            Button(allStrings.common.ok, role: .cancel) {}
        } message: { notice in
            Text(notice.text)
        }
    }

    @ViewBuilder private var resourcesPage: some View {
        if let page = destination(DashboardsRoute.resourcesAddress) {
            page
        } else {
            DashboardResourcesPage(host: host)
        }
    }

    private func list(_ items: [ManagedDashboard]) -> some View {
        HAInsetList {
            section(strings.builtIn, items.filter { $0.kind == .builtIn })
            section(strings.userCreated, items.filter { $0.kind == .userCreated })
        }
        .refreshable {
            await load()
        }
    }

    @ViewBuilder
    private func section(_ title: String, _ items: [ManagedDashboard]) -> some View {
        if !items.isEmpty {
            Section(title) {
                ForEach(items) { item in
                    DashboardsManagementRow(
                        dashboard: item,
                        title: strings.title(of: item),
                        actions: isAdmin ? item.actions : [],
                        onOpen: { host.context.perform(.navigate(path: "/\(item.urlPath)")) },
                        onAction: { perform($0, on: item) }
                    )
                    .confirmationDialog(
                        strings.confirmDeleteTitle(strings.title(of: item)),
                        isPresented: .asking($deleting, about: item),
                        titleVisibility: .visible
                    ) {
                        Button(allStrings.common.delete, role: .destructive) {
                            Task {
                                await delete(item)
                            }
                        }
                        Button(allStrings.common.cancel, role: .cancel) {}
                    } message: {
                        Text(strings.confirmDeleteText)
                    }
                }
            }
        }
    }

    private func perform(_ action: ManagedDashboardAction, on dashboard: ManagedDashboard) {
        switch action {
        case .setAsDefault:
            guard !dashboard.isDefault else {
                return
            }
            if dashboard.requiresAdmin {
                notice = DashboardsNotice(
                    title: strings.setDefaultAdminOnlyTitle,
                    text: strings.setDefaultAdminOnlyText
                )
            } else {
                settingDefault = dashboard
            }
        case .editPanel:
            editedPanel = dashboard
        case .edit:
            // The energy dashboard is edited in its own configuration.
            if dashboard.urlPath == ManagedDashboard.energyPanel {
                host.context.perform(.navigate(path: EnergyConfigRoute.prefix))
            } else {
                detail = DashboardDetailRequest(dashboard: dashboard)
            }
        case .duplicate:
            Task {
                await duplicate(dashboard)
            }
        case .delete:
            deleting = dashboard
        }
    }

    private func load() async {
        async let dashboardsAnswer = host.dashboards(.dashboards)
        async let panelsAnswer = host.dashboards(.panels)
        async let systemAnswer = host.dashboards(.systemData(.core))
        let (dashboardsResult, panelsResult, systemResult) = await (dashboardsAnswer, panelsAnswer, systemAnswer)
        switch dashboardsResult {
        case let .success(value):
            panels = try? panelsResult.get()
            systemData = (try? systemResult.get())?["value"]
            state = .loaded(ManagedDashboard.items(
                dashboards: value,
                panels: panels,
                defaultPanel: ManagedDashboard.defaultPanel(systemData: systemData)
            ))
        case let .failure(error):
            if state.value == nil {
                state = .failed(error.message)
            }
        }
    }

    /// `_handleSetAsDefault`: what is kept for everyone, with this dashboard as the one to open.
    private func setAsDefault(_ dashboard: ManagedDashboard) async {
        var core = systemData?.objectValue ?? [:]
        core["default_panel"] = .string(dashboard.urlPath)
        if case let .failure(error) = await host.dashboards(.saveSystemData(.core, .object(core))) {
            notice = DashboardsNotice(
                title: strings.setAsDefault,
                text: error.message ?? allStrings.common.unknownError
            )
        }
        await load()
    }

    private func delete(_ dashboard: ManagedDashboard) async {
        guard let id = dashboard.dashboardId else {
            return
        }
        let result = await host.dashboards(.deleteDashboard(id: id))
        detail = nil
        if case let .failure(error) = result {
            notice = DashboardsNotice(
                title: strings.delete,
                text: error.message ?? allStrings.common.unknownError
            )
        }
        await load()
    }

    /// `_handleDuplicate`: the dashboard's stored configuration, when it has one, goes to a new
    /// dashboard named after it.
    private func duplicate(_ dashboard: ManagedDashboard) async {
        var config: HADashboardValue?
        switch await host.dashboards(.dashboardConfig(urlPath: dashboard.urlPath, force: false)) {
        case let .success(value):
            config = value
        case let .failure(error):
            guard DashboardTakeControl.isMissingConfig(error.message) else {
                notice = DashboardsNotice(title: strings.duplicate, text: strings.duplicateFailed)
                return
            }
        }
        detail = DashboardDetailRequest(
            duplicating: dashboard,
            config: config,
            title: strings.duplicateTitle(strings.title(of: dashboard))
        )
    }
}

#Preview {
    NavigationStack {
        DashboardsManagementPage(host: DashboardPanelsPreviewHost())
    }
}
