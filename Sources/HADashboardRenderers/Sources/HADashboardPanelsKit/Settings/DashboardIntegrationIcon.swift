import HADashboardUIKit
import SwiftUI

/// An integration's icon, from Home Assistant's brands, as the repairs and integrations pages
/// show it.
public struct DashboardIntegrationIcon: View {
    let domain: String
    var size: CGFloat = 30
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dashboardBrandIcons) private var icons
    @State private var serverIcon: UIImage?
    /// Whether the server was asked and gave nothing, which leaves the public site.
    @State private var usesPublicSite = false

    public init(domain: String, size: CGFloat = 30) {
        self.domain = domain
        self.size = size
    }

    private var isDark: Bool { colorScheme == .dark }

    public var body: some View {
        Group {
            if let icon = icons?.cachedIcon(of: domain, isDark: isDark) ?? serverIcon {
                Image(uiImage: icon)
                    .resizable()
                    .scaledToFit()
            } else if icons == nil || usesPublicSite {
                AsyncImage(url: DashboardBrandIcons.publicURL(of: domain, isDark: isDark)) { image in
                    image
                        .resizable()
                        .scaledToFit()
                } placeholder: {
                    Color.clear
                }
            } else {
                Color.clear
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
        .task(id: DashboardBrandIcons.serverPath(of: domain, isDark: isDark)) {
            serverIcon = nil
            usesPublicSite = false
            guard let icons else {
                return
            }
            let icon = await icons.icon(of: domain, isDark: isDark)
            guard !Task.isCancelled else {
                return
            }
            serverIcon = icon
            usesPublicSite = icon == nil
        }
    }
}

#Preview {
    DashboardIntegrationIcon(domain: "homeassistant")
}
