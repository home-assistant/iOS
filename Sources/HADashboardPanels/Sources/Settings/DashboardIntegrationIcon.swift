import HADashboardUI
import SwiftUI

/// An integration's icon, from Home Assistant's brands, as the repairs and integrations pages
/// show it.
struct DashboardIntegrationIcon: View {
    let domain: String
    var size: CGFloat = 30
    @Environment(\.colorScheme) private var colorScheme

    /// `brandsUrl`: the integration's icon, in its version for dark backgrounds where it is dark.
    private var url: URL? {
        URL(string: "https://brands.home-assistant.io/_/\(domain)/\(colorScheme == .dark ? "dark_" : "")icon.png")
    }

    var body: some View {
        AsyncImage(url: url) { image in
            image
                .resizable()
                .scaledToFit()
        } placeholder: {
            Color.clear
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

#Preview {
    DashboardIntegrationIcon(domain: "homeassistant")
}
