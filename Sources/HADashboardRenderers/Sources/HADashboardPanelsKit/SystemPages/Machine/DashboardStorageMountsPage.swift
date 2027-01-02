import HADashboardUIKit
import SwiftUI

/// The storage mounted beside the data disk (the "Additional storage" card of
/// `ha-config-section-storage`): each with what it is used for, where it is and whether it is up,
/// and for one that failed the button that mounts it again.
public struct DashboardStorageMountsPage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<[SupervisorMount]>.loading
    @State private var reloading: String?
    @State private var failure: String?

    public init(host: Host) {
        self.host = host
    }

    private var strings: SystemPagesMachineStrings {
        pagesStrings.machine
    }

    public var body: some View {
        Group {
            switch state {
            case let .loaded(mounts) where mounts.isEmpty:
                HAEmptyStateView(icon: .nasIcon, description: strings.mountsNone) {}
            case let .loaded(mounts):
                HAInsetList {
                    ForEach(mounts) { mount in
                        row(mount)
                    }
                }
                .refreshable {
                    await load()
                }
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            }
        }
        .navigationTitle(strings.mountsTitle)
        .navigationBarTitleDisplayMode(.large)
        .systemPagesFailureAlert($failure)
        .task {
            await load()
        }
    }

    private func row(_ mount: SupervisorMount) -> some View {
        HStack {
            Label {
                VStack(alignment: .leading, spacing: 2) {
                    Text(mount.name)
                    Text(mount.summary)
                        .haFont(.footnote)
                        .haTextStyle(.secondary)
                    Text(
                        [
                            mount.usage.flatMap { strings.mountUsages[$0.rawValue] },
                            strings.mountTypes[mount.type.rawValue],
                        ]
                        .compactMap { $0 }
                        .joined(separator: " · ")
                    )
                    .haFont(.footnote)
                    .haTextStyle(.secondary)
                }
            } icon: {
                MaterialDesignIconsImage(icon: icon(of: mount), size: 24)
            }
            Spacer(minLength: 8)
            if mount.state == .failed {
                if reloading == mount.name {
                    ProgressView()
                } else {
                    Button {
                        Task {
                            await reload(mount)
                        }
                    } label: {
                        Label(strings.mountsReload, systemSymbol: .arrowClockwise)
                            .labelStyle(.iconOnly)
                    }
                    .buttonStyle(.haBorderless)
                    .tint(Color.haErrorColor)
                }
            }
        }
    }

    /// The frontend's icons: what the storage is used for.
    private func icon(of mount: SupervisorMount) -> MaterialDesignIcons {
        switch mount.usage {
        case .media: .playBoxIcon
        case .share: .folderIcon
        default: .backupRestoreIcon
        }
    }

    private func load() async {
        switch await host.systemPages(.supervisorMounts) {
        case let .success(value):
            state = .loaded(SupervisorMount.list(value: value))
        case let .failure(error):
            if state.value == nil {
                state = .failed(error.message)
            }
        }
    }

    /// `_reloadMount`: what the Supervisor refuses is said, and the list is read again.
    private func reload(_ mount: SupervisorMount) async {
        reloading = mount.name
        defer { reloading = nil }
        if case let .failure(error) = await host.systemPages(.reloadMount(name: mount.name)) {
            failure = error.message
        }
        await load()
    }
}

#Preview {
    NavigationStack {
        DashboardStorageMountsPage(host: SystemPagesMachineFixtures.host())
    }
}
