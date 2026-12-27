import SFSafeSymbols
import Shared
import SwiftUI

/// The avatar menu's entries: Edit profile, then the other servers to switch to.
@available(iOS 26, *)
struct NativeTabBarProfileMenuItems: View {
    @Environment(\.appSettingsPresenter) private var appSettingsPresenter
    let viewModel: NativeTabBarViewModel
    let profile: MacSidebarItem
    /// Whether they are the native home's, whose bar has no gear of its own: Settings is among
    /// them then, and the experiment's debug menu.
    var isInNativeHome = false

    var body: some View {
        Button {
            viewModel.open(profile)
        } label: {
            Label(L10n.TabBar.More.editProfile, systemSymbol: .personCropCircle)
        }
        if isInNativeHome {
            // The same Settings the gear opens: Home Assistant's for those who can open it, the
            // app's own otherwise.
            Button {
                viewModel.openSettings(using: appSettingsPresenter, zoomingFrom: nil)
            } label: {
                Label(L10n.Mac.Sidebar.settings, systemSymbol: .gearshape)
            }
            // While Native Home is an experiment: a short way to what is being tried in it.
            Menu {
                Button {
                    NativeHomeConfiguration.shared.isPresented = true
                } label: {
                    Label(L10n.NativeHome.Debug.configuration, systemSymbol: .sliderHorizontal3)
                }
            } label: {
                Label(FrontendStrings.uiPanelConfigVoiceAssistantsAssistantsPipelineDetailDebug, systemSymbol: .ladybug)
            }
        }
        if viewModel.hasMultipleServers {
            Section(L10n.TabBar.More.otherServers) {
                ForEach(viewModel.otherServers, id: \.identifier) { server in
                    Button {
                        viewModel.open(server: server)
                    } label: {
                        Text(server.info.name)
                    }
                }
            }
        }
    }
}

@available(iOS 26, *)
#Preview {
    let viewModel = NativeTabBarViewModel.preview(additionalServers: [ServerFixture.withRemoteConnection])
    Menu {
        if let profile = viewModel.profileItem {
            NativeTabBarProfileMenuItems(viewModel: viewModel, profile: profile)
        }
    } label: {
        Text(viewModel.sidebar.server.info.name)
    }
}
