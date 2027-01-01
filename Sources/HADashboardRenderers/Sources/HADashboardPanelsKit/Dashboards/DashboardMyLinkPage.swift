import HADashboardUIKit
import SwiftUI

/// A My link on its way to its page (`ha-panel-my`): it is resolved against the integrations the
/// server has loaded, and the host is sent to where it leads. When it leads nowhere, what the
/// frontend's error screen says is said here, with the link to the list of supported redirects.
public struct DashboardMyLinkPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardsStrings) private var strings
    @Environment(\.openURL) private var openURL
    @ObservedObject private var host: Host
    private let link: MyLink
    @State private var hasNavigated = false

    public init(host: Host, link: MyLink) {
        self.host = host
        self.link = link
    }

    private var resolution: MyLinkResolution {
        MyLinkResolver.resolve(link, loadedComponents: host.context.hass.components)
    }

    public var body: some View {
        Group {
            switch resolution {
            case .destination:
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            case .appConfiguration:
                // The app is the one drawing this: its settings are its own to open.
                HAEmptyStateView(icon: .cogIcon, description: nil) {}
            case let .failure(failure):
                HAEmptyStateView(
                    icon: .alertCircleOutlineIcon,
                    description: strings.myLinks.message(for: failure)
                ) {
                    if failure.kind == .notSupported, let address = URL(string: strings.myLinks.faqAddress) {
                        Button(strings.myLinks.faqLink) {
                            openURL(address)
                        }
                        .buttonStyle(.linkButton)
                    }
                }
            }
        }
        .task {
            guard !hasNavigated, case let .destination(destination) = resolution else {
                return
            }
            hasNavigated = true
            // The settings are an administrator's, and what leaves the frontend is not a page.
            guard !destination.leavesFrontend,
                  !destination.requiresAdmin || host.context.hass.user?.isAdmin == true else {
                host.presentUnavailable(destination.address)
                return
            }
            host.context.perform(.navigate(path: destination.address))
        }
    }
}

#Preview {
    DashboardMyLinkPage(host: DashboardPanelsPreviewHost(), link: MyLink(key: "nope"))
}
