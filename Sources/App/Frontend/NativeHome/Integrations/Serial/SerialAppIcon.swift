import HADashboardPanelsKit
import SwiftUI

/// An app's icon by its slug (`ha-app-icon`), or a puzzle piece for one that has none.
struct SerialAppIcon<Host: DashboardIntegrationsHost>: View {
    @ObservedObject var host: Host
    let slug: String?
    var size: CGFloat = 24
    @State private var url: URL?

    private var fallback: some View {
        MaterialDesignIconsImage(icon: .puzzleIcon, size: size)
    }

    var body: some View {
        Group {
            if let url {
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
        .task(id: slug) {
            guard let slug else {
                url = nil
                return
            }
            url = await host.serverURL("/api/hassio/addons/\(slug)/icon")
        }
    }
}

#Preview {
    SerialAppIcon(host: DashboardIntegrationsPreviewFixtures.host(), slug: "core_mosquitto")
        .padding()
}
