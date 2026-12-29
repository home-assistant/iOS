import Shared
import SwiftUI

/// App Labs: the page opened from the More tab's list, as the cover over the whole screen shows
/// it, with the button that closes it back into the list.
@available(iOS 26, *)
struct NativeTabBarMorePage: View {
    @ObservedObject var viewModel: NativeTabBarViewModel

    var body: some View {
        let page = viewModel.morePage
        NativeHomePage(viewModel: viewModel.nativeHome, address: page.address, title: page.title) {
            // First in the bar: as a cancellation action it would come after the menu of a page's views.
            ToolbarItem(placement: .topBarLeading) {
                CloseButton(alternativeAction: { viewModel.closeMorePage() })
                    .tint(.primary)
            }
            // The tabs have it from the items of their own bar, which the cover does not show.
            #if !targetEnvironment(macCatalyst)
            if #available(iOS 27.0, *) {
                NativeHomeConnectingItem(viewModel: viewModel.nativeHome)
            }
            #endif
        }
        .environment(\.dashboardBarHasLeadingItems, true)
        .nativeHomeThemeRebuild(viewModel.nativeHome)
        .modifier(NativeHomeChrome(viewModel: viewModel.nativeHome, level: .cover))
        // What the pages say about their server, which the tab bar under the cover cannot.
        .modifier(NativeHomeStatusAccessoryModifier(viewModel: viewModel.nativeHome, level: .cover))
        .tint(viewModel.pageTint)
        .haSystemSpinners()
        .haSoftTopEdge()
    }
}

@available(iOS 26, *)
#Preview {
    NativeTabBarMorePage(viewModel: .preview())
}
