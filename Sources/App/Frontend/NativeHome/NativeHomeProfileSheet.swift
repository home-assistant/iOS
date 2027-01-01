import HADashboardPanelsKit
import Shared
import SwiftUI

/// The user's profile in a sheet over whatever is on screen, which the picture's "Edit profile" opens.
struct NativeHomeProfileSheet: View {
    @ObservedObject var viewModel: NativeHomeViewModel

    var body: some View {
        DashboardProfilePage(
            host: viewModel,
            address: nil,
            // It is called by the user's name, which they may change on it.
            title: viewModel.context.hass.user?.name ?? FrontendStrings.panelProfile
        ) {
            ToolbarItem(placement: .topBarLeading) {
                CloseButton(alternativeAction: { viewModel.router.isShowingProfile = false })
                    .tint(.primary)
            }
        } menuItems: {
            // The page's menu belongs to the page the sheet is over.
            ToolbarItemGroup(placement: .topBarTrailing) {}
        }
        .environment(\.dashboardBarHasLeadingItems, true)
    }
}

#Preview {
    let viewModel = NativeHomeViewModel(server: ServerFixture.standard)
    NativeHomeProfileSheet(viewModel: viewModel)
        .nativeHomeEnvironment(viewModel)
}
