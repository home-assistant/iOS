import Shared
import SwiftUI

/// A pinned page's tab: the frontend, with the avatar and bell in the bar beside it wherever the bars run vertically.
@available(iOS 26, *)
struct NativeTabBarFrontendTabView: View {
    @ObservedObject var viewModel: NativeTabBarViewModel
    let item: NativeTabBarItem
    let webViewController: WebViewController?
    let frontendOpacity: Double
    let frontendIgnoredSafeAreaEdges: Edge.Set
    let showsBarItems: Bool
    let avatar: UIImage
    let onNeedsWebViewController: () -> Void

    var body: some View {
        ZStack {
            if showsBarItems {
                NavigationStack {
                    Color.clear
                        .toolbar {
                            NativeTabBarBarItems(viewModel: viewModel, avatar: avatar, isShown: true)
                        }
                        .toolbarBackground(.hidden, for: .navigationBar)
                }
            }
            NativeTabBarFrontendSlot(
                controller: webViewController,
                isActive: viewModel.selection == item.tab,
                onNeedsController: onNeedsWebViewController
            )
            .opacity(frontendOpacity)
            .ignoresSafeArea(edges: frontendIgnoredSafeAreaEdges)
            // App Labs: the native home covers the frontend while this tab shows the home dashboard.
            .nativeHome(
                viewModel: viewModel.nativeHome,
                overlayState: viewModel.overlayState,
                webViewController: webViewController,
                isActive: viewModel.selection == item.tab
            ) {
                // The native home has a bar of its own over this tab's, so it carries the same items.
                // The picture on any phone; the bell with it where a vertical bar holds them.
                NativeTabBarBarItems(
                    viewModel: viewModel,
                    avatar: avatar,
                    isShown: true,
                    showsNotifications: showsBarItems,
                    isInNativeHome: true
                )
            }
        }
    }
}

@available(iOS 26, *)
#Preview {
    let viewModel = NativeTabBarViewModel.preview()
    NativeTabBarFrontendTabView(
        viewModel: viewModel,
        item: viewModel.tabItems[0],
        webViewController: nil,
        frontendOpacity: 1,
        frontendIgnoredSafeAreaEdges: .all,
        showsBarItems: true,
        avatar: NativeTabBarAvatarImage.circular(nil, initial: "B", size: NativeTabBarAvatarImage.barButtonSize),
        onNeedsWebViewController: {}
    )
}
