import HADashboardUIKit
import SwiftUI

/// An app's icon as the server serves it, or a puzzle piece (an arrow for an app with an update)
/// for an app that has none (`ha-app-icon` in `supervisor-apps-card-content`).
struct AppIconView<Host: DashboardAppsHost>: View {
    @ObservedObject var host: Host
    let app: SupervisorApp
    var size: CGFloat = 40
    @State private var url: URL?

    private var fallback: some View {
        MaterialDesignIconsImage(icon: app.isUpdateAvailable ? .arrowUpBoldCircleIcon : .puzzleIcon, size: size * 0.8)
            .foregroundStyle(app.isUpdateAvailable ? Color.haPrimary : Color.secondary)
    }

    var body: some View {
        Group {
            if app.hasIcon, let url {
                AsyncImage(url: url) { image in
                    image
                        .resizable()
                        .scaledToFit()
                } placeholder: {
                    fallback
                }
            } else {
                fallback
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
        .task(id: app.slug) {
            url = app.hasIcon ? await host.serverURL(app.iconPath) : nil
        }
    }
}

#Preview {
    AppIconView(host: DashboardAppsPreviewFixtures.host(), app: DashboardAppsPreviewServer.app("core_mosquitto"))
        .padding()
}
