import HADashboardUIKit
import SwiftUI

/// One folder of the media browser: its items as a grid or a list, as its class asks, read from the
/// player or the server when it opens. Picking an item that opens goes into it; one that only plays
/// plays.
struct DashboardMediaFolderView<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @ObservedObject var host: Host
    let player: MediaBrowsePlayer
    /// The folder; `nil` for the root.
    let item: MediaBrowseItem?
    /// What the root is called, as the page is.
    let rootTitle: String
    let onOpen: (MediaBrowseItem) -> Void
    let onPlay: (MediaBrowseItem) -> Void

    @State private var phase = Phase.loading
    /// How many times the folder was read.
    @State private var loads = 0

    private enum Phase {
        case loading
        case loaded(MediaBrowseItem)
        case failed(String?)
    }

    var body: some View {
        content
            .navigationTitle(title)
            .task(id: "\(player.addressComponent)|\(item?.id ?? "")") {
                await load()
            }
    }

    /// The folder's title as the server gives it once read: one opened from an address is known
    /// only by its id until then.
    private var title: String {
        if item != nil, case let .loaded(folder) = phase {
            return folder.title
        }
        return item?.title ?? rootTitle
    }

    @ViewBuilder private var content: some View {
        switch phase {
        case .loading:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case let .failed(message):
            HAEmptyStateView(icon: .alertCircleOutlineIcon, heading: strings.mediaBrowserError, description: message) {
                Button(strings.mediaBrowserRetry) {
                    Task { await load() }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        case let .loaded(folder):
            if folder.children.isEmpty {
                HAEmptyStateView(icon: folder.mediaClass.icon, description: strings.mediaBrowserNoItems) {}
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if folder.childrenLayout == .grid {
                grid(folder)
            } else {
                list(folder)
            }
        }
    }

    private func grid(_ folder: MediaBrowseItem) -> some View {
        ScrollView {
            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 150), spacing: DesignSystem.Spaces.two, alignment: .top)],
                spacing: DesignSystem.Spaces.three
            ) {
                ForEach(folder.children) { child in
                    Button {
                        pick(child)
                    } label: {
                        DashboardMediaGridItem(
                            item: child,
                            isPortrait: folder.childrenMediaClass?.isPortrait == true
                        ) {
                            onPlay(child)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(DesignSystem.Spaces.two)
            notShown(folder)
                .padding(.horizontal, DesignSystem.Spaces.two)
        }
    }

    private func list(_ folder: MediaBrowseItem) -> some View {
        HAInsetList {
            Section {
                ForEach(folder.children) { child in
                    DashboardMediaListRow(
                        item: child,
                        showsImage: folder.childrenMediaClass?.showsListImages ?? child.mediaClass.showsListImages,
                        onPick: { pick(child) },
                        onPlay: { onPlay(child) }
                    )
                }
            } footer: {
                notShown(folder)
            }
        }
    }

    @ViewBuilder private func notShown(_ folder: MediaBrowseItem) -> some View {
        if folder.notShown > 0 {
            Text(strings.mediaBrowserNotShown(folder.notShown))
                .haFont(.footnote)
                .haTextStyle(.secondary)
        }
    }

    /// As the frontend: an item that opens is opened, its play button plays it; one that only
    /// plays is played.
    private func pick(_ child: MediaBrowseItem) {
        if child.canExpand {
            onOpen(child)
        } else if child.canPlay {
            onPlay(child)
        }
    }

    private func load() async {
        loads += 1
        let load = loads
        phase = .loading
        let answer = await host.browseMedia(player: player, item: item)
        // Another player was chosen meanwhile, or the folder asked for again.
        guard load == loads else {
            return
        }
        switch answer {
        case let .success(folder):
            phase = .loaded(folder)
        case let .failure(error):
            phase = .failed(error.message)
        }
    }
}

#Preview {
    NavigationStack {
        DashboardMediaFolderView(
            host: DashboardPanelsPreviewHost(),
            player: .thisDevice,
            item: nil,
            rootTitle: "Media",
            onOpen: { _ in },
            onPlay: { _ in }
        )
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
