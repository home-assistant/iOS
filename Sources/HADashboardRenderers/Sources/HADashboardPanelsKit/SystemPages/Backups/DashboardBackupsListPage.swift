import HADashboardUIKit
import SwiftUI

/// Every backup (`ha-config-backup-backups`), under the system's bar: a search, the bar's filter by
/// type (a link's `type` starts it), and each backup pushing its details.
public struct DashboardBackupsListPage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<BackupOverview>.loading
    @State private var search: String
    @State private var types: Set<BackupType>
    /// Whether the server runs a Supervisor: folders, apps and app-update backups only exist with one.
    @State private var hasSupervisor = false

    /// - Parameter query: The address's query: `search`, and `type` once per type shown.
    public init(host: Host, query: SystemPagesQuery = SystemPagesQuery()) {
        self.host = host
        _search = State(initialValue: query["search"] ?? "")
        _types = State(initialValue: Set(query.all("type").compactMap { type in
            type.isEmpty || type == "all" ? nil : BackupType(rawValue: type) ?? .unknown
        }))
    }

    private var strings: SystemPagesBackupStrings {
        pagesStrings.backup
    }

    /// `getBackupTypes`: app-update backups only with a Supervisor.
    private var offeredTypes: [BackupType] {
        hasSupervisor ? [.automatic, .appUpdate, .manual] : [.automatic, .manual]
    }

    public var body: some View {
        Group {
            switch state {
            case let .loaded(overview):
                list(overview.filtered(search: search, types: types, hasSupervisor: hasSupervisor))
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            }
        }
        .navigationTitle(strings.myBackups)
        .navigationBarTitleDisplayMode(.large)
        .searchable(text: $search)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Button {
                        types = []
                    } label: {
                        filterLabel(strings.typeAll, isOn: types.isEmpty)
                    }
                    ForEach(offeredTypes, id: \.self) { type in
                        Button {
                            types = types == [type] ? [] : [type]
                        } label: {
                            filterLabel(strings.name(of: type), isOn: types.contains(type))
                        }
                    }
                } label: {
                    Label(
                        strings.type,
                        systemSymbol: types.isEmpty ? .line3HorizontalDecrease : .line3HorizontalDecreaseCircleFill
                    )
                }
            }
        }
        .task {
            await load()
        }
    }

    @ViewBuilder
    private func filterLabel(_ title: String, isOn: Bool) -> some View {
        if isOn {
            Label(title, systemSymbol: .checkmark)
        } else {
            Text(title)
        }
    }

    @ViewBuilder
    private func list(_ backups: [BackupContent]) -> some View {
        if backups.isEmpty {
            HAEmptyStateView(icon: .backupRestoreIcon, description: strings.noBackups) {}
        } else {
            HAInsetList {
                ForEach(backups) { backup in
                    NavigationLink {
                        DashboardBackupDetailsPage(host: host, backupId: backup.id)
                            .modifier(host.surroundings())
                    } label: {
                        DashboardBackupContentRow(
                            backup: backup,
                            hasSupervisor: hasSupervisor,
                            presenter: host.context.presenter
                        )
                    }
                }
            }
            .refreshable {
                await load()
            }
        }
    }

    private func load() async {
        hasSupervisor = await SystemPagesComponents.hasSupervisor(host)
        switch await host.systemPages(.backupInfo) {
        case let .success(value):
            state = .loaded(BackupOverview(value: value))
        case let .failure(error):
            if state.value == nil {
                state = .failed(error.message)
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardBackupsListPage(host: DashboardSystemPagesPreviewHost())
    }
}
