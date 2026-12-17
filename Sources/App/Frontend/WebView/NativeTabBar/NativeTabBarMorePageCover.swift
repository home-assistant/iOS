import Shared
import SwiftUI

/// App Labs: a page opened from the More tab's list, over the whole screen, growing out of the row
/// that was tapped and closing back into it.
///
/// It is one of the app's own pages, so it carries what those present over themselves: a sheet
/// presents from the screen on top, and this is it while it is up.
@available(iOS 26, *)
struct NativeTabBarMorePageCover: ViewModifier {
    @ObservedObject var viewModel: NativeTabBarViewModel
    /// Whether the native home is on. With it off the More tab shows the frontend instead.
    let isNativeHome: Bool
    @Environment(\.serverSelectionNamespace) private var transitionNamespace

    func body(content: Content) -> some View {
        content
            .fullScreenCover(isPresented: Binding(
                get: { isNativeHome && viewModel.isShowingMorePage },
                set: { isPresented in
                    if !isPresented {
                        viewModel.closeMorePage()
                    }
                }
            )) {
                let page = viewModel.morePage
                NativeHomePage(viewModel: viewModel.nativeHome, address: page.address, title: page.title) {
                    ToolbarItem(placement: .cancellationAction) {
                        CloseButton(alternativeAction: { viewModel.closeMorePage() })
                            .tint(.primary)
                    }
                }
                .modifier(NativeHomeChrome(viewModel: viewModel.nativeHome, level: .cover))
                .tint(viewModel.accentColor)
                .modify { view in
                    if let transitionNamespace, let itemId = MacSidebarItemsBuilder.itemId(forPath: page.address) {
                        view.navigationTransition(.zoom(
                            sourceID: NativeTabBarViewModel.morePageTransitionID(itemId: itemId),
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
    Color.clear
        .modifier(NativeTabBarMorePageCover(viewModel: .preview(), isNativeHome: false))
}
