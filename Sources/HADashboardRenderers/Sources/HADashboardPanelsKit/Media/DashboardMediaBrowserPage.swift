import HADashboardUIKit
import HAKit
import SFSafeSymbols
import SwiftUI

/// The media browser (`ha-panel-media-browser`): the media a player offers, or the server's own
/// media to play on this device, folder by folder. The player is picked in the bar, and what it
/// plays shows at the foot of the page.
public struct DashboardMediaBrowserPage<
    Host: DashboardPanelsHost,
    BarItems: ToolbarContent,
    MenuItems: ToolbarContent
>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @ObservedObject private var host: Host
    @ObservedObject private var states: DashboardStateStore
    @State private var player: MediaBrowsePlayer
    @State private var path: [MediaBrowseItem] = []
    @State private var localItem: DashboardMediaLocalItem?
    @State private var error: String?

    private let title: String
    private let barItems: BarItems
    private let menuItems: MenuItems

    /// - Parameter address: the page's address, `/media-browser/<player>/<folder>/…`, which names
    ///   the player and the folders to open on.
    public init(
        host: Host,
        address: String?,
        title: String,
        @ToolbarContentBuilder barItems: () -> BarItems,
        @ToolbarContentBuilder menuItems: () -> MenuItems
    ) {
        self.host = host
        self.states = host.context.states
        let components = (address ?? "").split(separator: "?").first?.split(separator: "/") ?? []
        self
            ._player =
            State(initialValue: MediaBrowsePlayer(addressComponent: components.dropFirst().first.map(String.init)))
        self._path = State(initialValue: MediaBrowseItem.folders(inAddress: address))
        self.title = title
        self.barItems = barItems()
        self.menuItems = menuItems()
    }

    private var context: DashboardContext {
        host.context
    }

    public var body: some View {
        let players = MediaBrowsePlayer.players(in: Array(states.all)) { entity in
            context.presenter.name(entityId: entity.entityId, entity: entity)
        }
        NavigationStack(path: $path) {
            folder(nil)
                .navigationDestination(for: MediaBrowseItem.self) { item in
                    folder(item)
                }
                .toolbar {
                    barItems
                    ToolbarItem(placement: .topBarTrailing) {
                        playerMenu(players)
                    }
                    menuItems
                }
        }
        .modifier(DashboardScreenBar(edge: .bottom) {
            if case let .entity(entityId) = player {
                DashboardMediaNowPlayingBar(entity: states.observable(for: entityId))
                    .padding(.horizontal, DesignSystem.Spaces.two)
                    .padding(.bottom, DesignSystem.Spaces.one)
            }
        })
        .sheet(item: $localItem) { item in
            DashboardMediaLocalPlayer(item: item)
        }
        .alert(
            strings.mediaBrowserError,
            isPresented: Binding(get: { error != nil }, set: {
                if !$0 {
                    error = nil
                }
            })
        ) {
            Button(strings.okLabel, role: .cancel) {}
        } message: {
            Text(error ?? "")
        }
        .modifier(host.surroundings())
        // A player that has gone (or that this server never had) leaves this device's.
        .onAppear {
            leaveMissingPlayer(players.map(\.entityId))
        }
        .onChange(of: players.map(\.entityId), perform: leaveMissingPlayer)
        // The first states may have no player in them.
        .onChange(of: states.all.isEmpty) { _ in
            leaveMissingPlayer(players.map(\.entityId))
        }
    }

    private func leaveMissingPlayer(_ ids: [String]) {
        // Before the states are known, no player is.
        guard !states.all.isEmpty, case let .entity(entityId) = player, !ids.contains(entityId) else {
            return
        }
        // Its folders are not another's.
        path = []
        player = .thisDevice
    }

    private func folder(_ item: MediaBrowseItem?) -> some View {
        DashboardMediaFolderView(
            host: host,
            player: player,
            item: item,
            rootTitle: title,
            onOpen: { path.append($0) },
            onPlay: play
        )
        .navigationBarTitleDisplayMode(item == nil ? .automatic : .inline)
        .dashboardBarStyle()
    }

    private func playerMenu(_ players: [HAEntity]) -> some View {
        Menu {
            Picker(strings.mediaBrowserChoosePlayer, selection: Binding(
                get: { player },
                set: { choice in
                    guard choice != player else {
                        return
                    }
                    path = []
                    player = choice
                }
            )) {
                Label(strings.mediaBrowserThisDevice, systemSymbol: .iphone)
                    .tag(MediaBrowsePlayer.thisDevice)
                ForEach(players, id: \.entityId) { entity in
                    Text(context.presenter.name(entityId: entity.entityId, entity: entity))
                        .tag(MediaBrowsePlayer.entity(entity.entityId))
                }
            }
        } label: {
            Label(strings.mediaBrowserChoosePlayer, systemSymbol: .hifispeaker)
        }
    }

    private func play(_ item: MediaBrowseItem) {
        switch MediaPick(item: item, player: player) {
        case let .playOnEntity(entityId, data):
            context.callService(domain: .mediaPlayer, service: .playMedia, entityId: entityId, data: data)
        case let .showCamera(entityId):
            context.perform(.moreInfo(entityId: entityId))
        case let .resolveAndPlayHere(contentId):
            Task {
                switch await host.resolveMedia(contentId: contentId) {
                case let .success(resolved):
                    guard let url = await host.serverURL(resolved.url) else {
                        error = nil
                        return
                    }
                    localItem = DashboardMediaLocalItem(title: item.title, url: url, isImage: resolved.isImage)
                case let .failure(failure):
                    error = failure.message ?? ""
                }
            }
        }
    }
}

#Preview {
    DashboardMediaBrowserPage(host: DashboardPanelsPreviewHost(), address: "/media-browser/browser", title: "Media") {
        ToolbarItem(placement: .topBarTrailing) {
            Image(systemSymbol: .bell)
        }
    } menuItems: {
        ToolbarItem(placement: .topBarTrailing) {
            Image(systemSymbol: .ellipsis)
        }
    }
}
