import SFSafeSymbols
import Shared
import SwiftUI

/// The App Labs native iOS tab bar.
@available(iOS 26, *)
struct NativeTabBarContainerView: View {
    private enum Constants {
        static var tabIconSize: CGFloat { 24 }
    }

    @ObservedObject var viewModel: NativeTabBarViewModel
    @Environment(\.serverSelectionNamespace) private var transitionNamespace
    @State private var hasVerticalBar = false
    /// Whether the native home is on: the app's, or one a test hands in.
    @ObservedObject var nativeHome = NativeHomeState.shared
    let webViewController: WebViewController?
    let frontendOpacity: Double
    let frontendIgnoredSafeAreaEdges: Edge.Set
    let onNeedsWebViewController: () -> Void

    /// The bar hides behind the frontend's more-info dialog: the dialog covers the page the bar would switch
    /// away from, and the frontend reports when it closes or navigates.
    private var tabBarVisibility: Visibility {
        viewModel.isTabBarHidden ? .hidden : .automatic
    }

    var body: some View {
        // The picture is needed wherever it is shown: in the vertical bar, and in the native
        // home's own bar on any phone.
        NativeTabBarAvatarLoader(viewModel: viewModel, isActive: hasVerticalBar || nativeHome.isEnabled) { avatar in
            tabs(avatar: avatar)
        }
        // Everything native under the tabs, their bar, the picture in it and what they present is
        // drawn in the server's theme.
        .nativeHomeTheme(nativeHome.isEnabled ? viewModel.nativeHome : nil)
        // The app's own screens are the native home's to theme only while it is on.
        .onChange(of: nativeHome.isEnabled) { _, isEnabled in
            HAThemeStore.current = isEnabled ? viewModel.nativeHome.themePalette : nil
        }
        .onAppear { viewModel.start() }
        .onDisappear { viewModel.stop() }
    }

    /// The native home has a bar of its own on every page, so it carries the tab's items: the picture
    /// on any phone, and the bell with it where a vertical bar holds them.
    @ToolbarContentBuilder
    private func nativeHomeBarItems(avatar: UIImage) -> some ToolbarContent {
        NativeTabBarBarItems(
            viewModel: viewModel,
            avatar: avatar,
            isShown: true,
            isInNativeHome: true
        )
    }

    private func tabs(avatar: UIImage) -> some View {
        TabView(selection: Binding(
            get: { viewModel.selection },
            set: { viewModel.didSelect($0) }
        )) {
            ForEach(viewModel.regularTabItems) { item in
                Tab(value: item.tab) {
                    Group {
                        if item.sidebarItem != nil, nativeHome.isEnabled {
                            // App Labs: the app's own page, with no web frontend anywhere.
                            NativeHomePage(
                                viewModel: viewModel.nativeHome,
                                address: viewModel.address(for: item),
                                title: item.title
                            ) {
                                nativeHomeBarItems(avatar: avatar)
                            }
                            .nativeHomeThemeRebuild(viewModel.nativeHome)
                            // The page is over the tab bar, which says whether it has the search.
                            .environment(\.nativeHomeTabBarHasSearch, viewModel.hasSearchTab)
                        } else if item.sidebarItem != nil {
                            NativeTabBarFrontendTabView(
                                viewModel: viewModel,
                                item: item,
                                webViewController: webViewController,
                                frontendOpacity: frontendOpacity,
                                frontendIgnoredSafeAreaEdges: frontendIgnoredSafeAreaEdges,
                                showsBarItems: hasVerticalBar,
                                avatar: avatar,
                                onNeedsWebViewController: onNeedsWebViewController
                            )
                        } else {
                            Color.clear
                        }
                    }
                    .toolbarVisibility(tabBarVisibility, for: .tabBar)
                } label: {
                    Label {
                        Text(item.title)
                    } icon: {
                        Image(uiImage: item.icon.image(
                            ofSize: .init(width: Constants.tabIconSize, height: Constants.tabIconSize),
                            color: .label
                        ))
                        .renderingMode(.template)
                    }
                }
            }
            Tab(value: NativeTabBarTab.more) {
                ZStack {
                    NavigationStack {
                        NativeTabBarMoreView(viewModel: viewModel, usesVerticalBar: hasVerticalBar, avatar: avatar)
                    }
                    .haSoftTopEdge()
                    .nativeHomeThemeRebuild(nativeHome.isEnabled ? viewModel.nativeHome : nil)
                    if viewModel.moreShowsFrontend, !nativeHome.isEnabled {
                        NativeTabBarFrontendSlot(
                            controller: webViewController,
                            isActive: viewModel.selection == .more,
                            onNeedsController: onNeedsWebViewController
                        )
                        .opacity(frontendOpacity)
                        .ignoresSafeArea(edges: frontendIgnoredSafeAreaEdges)
                        .transition(.move(edge: .trailing))
                    }
                }
                .animation(DesignSystem.Animation.easeInOutFaster, value: viewModel.moreShowsFrontend)
                .toolbarVisibility(tabBarVisibility, for: .tabBar)
            } label: {
                Label(L10n.TabBar.More.title, systemSymbol: .ellipsis)
            }
            if let searchRoleItem = viewModel.searchRoleItem {
                if searchRoleItem.kind == .search {
                    Tab(value: NativeTabBarTab.search, role: .search) {
                        if nativeHome.isEnabled {
                            // App Labs: the app's own search, as the tab itself rather than a sheet
                            // opened over another tab.
                            NativeHomeSearchView(viewModel: viewModel.nativeHome) {
                                viewModel.leaveSearch()
                            }
                            .nativeHomeEnvironment(viewModel.nativeHome)
                            .nativeHomeThemeRebuild(viewModel.nativeHome)
                        } else {
                            Color.clear
                        }
                    }
                } else {
                    Tab(value: searchRoleItem.tab, role: .search) {
                        Color.clear
                    } label: {
                        Label {
                            Text(searchRoleItem.title)
                        } icon: {
                            Image(uiImage: searchRoleItem.icon.image(
                                ofSize: .init(width: Constants.tabIconSize, height: Constants.tabIconSize),
                                color: .label
                            ))
                            .renderingMode(.template)
                        }
                    }
                }
            }
        }
        // App Labs: what the pages say about their server over the tab bar: that it is starting,
        // or out of reach.
        .modifier(NativeHomeStatusAccessoryModifier(
            viewModel: viewModel.nativeHome,
            level: .tabs(isCovered: viewModel.isShowingMorePage)
        ))
        .tabViewSearchActivation(.searchTabSelection)
        .tabBarMinimizeBehavior(.onScrollDown)
        .animation(DesignSystem.Animation.easeInOutFaster, value: viewModel.isTabBarHidden)
        .background(NativeTabBarLongPressInstaller {
            viewModel.showCustomize(zoomingFromButton: false)
        })
        .background(VerticalBarObserver(hasVerticalBar: $hasVerticalBar))
        // App Labs: a page opened from the More tab's list is the app's own, over the whole screen.
        .modifier(NativeTabBarMorePageCover(viewModel: viewModel, isNativeHome: nativeHome.isEnabled))
        // App Labs: what the app's own pages present, over whichever tab is on screen.
        .modify { view in
            if nativeHome.isEnabled {
                view.modifier(NativeHomeChrome(
                    viewModel: viewModel.nativeHome,
                    level: .tabs(isCovered: viewModel.isShowingMorePage)
                ))
            } else {
                view
            }
        }
        .modifier(NativeTabBarTintModifier(viewModel: viewModel, nativeHome: viewModel.nativeHome))
        // The pages, and what they present, keep their actions out of the column.
        .environment(\.nativeHomeHasVerticalBar, hasVerticalBar)
        .onChange(of: hasVerticalBar, initial: true) { _, hasVerticalBar in
            viewModel.usesVerticalBar = hasVerticalBar
        }
        // The server's notifications, in the app's own screen where the frontend has its drawer. The
        // native home presents them from its pages.
        .sheet(isPresented: $viewModel.showsNotifications) {
            NativeHomeNotificationsView(viewModel: viewModel.notifications)
        }
        .sheet(isPresented: $viewModel.showsCustomize) {
            NavigationStack {
                NativeTabBarCustomizeView(viewModel: viewModel)
                    .toolbar {
                        ToolbarItem(placement: .topBarLeading) {
                            CloseButton {
                                viewModel.showsCustomize = false
                            }
                        }
                    }
            }
            .haSoftTopEdge()
            .modify { view in
                if viewModel.customizeZoomsFromButton, let transitionNamespace {
                    view.navigationTransition(.zoom(
                        sourceID: NativeTabBarViewModel.customizeTransitionID,
                        in: transitionNamespace
                    ))
                } else {
                    view
                }
            }
        }
    }
}

@available(iOS 26, *)
#Preview {
    NativeTabBarContainerView(
        viewModel: .preview(),
        webViewController: nil,
        frontendOpacity: 1,
        frontendIgnoredSafeAreaEdges: .all,
        onNeedsWebViewController: {}
    )
}
