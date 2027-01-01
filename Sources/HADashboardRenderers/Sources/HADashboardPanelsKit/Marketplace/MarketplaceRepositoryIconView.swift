import HADashboardUIKit
import SwiftUI

/// The icon of a repository: an integration's brand as the Marketplace serves it, or the icon of
/// its type, which also stands in until there is a picture.
struct MarketplaceRepositoryIconView: View {
    let repository: MarketplaceRepository
    var size: CGFloat = 36
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dashboardBrandIcons) private var icons
    @State private var picture: UIImage?

    private var path: String? {
        MarketplaceRepositoryIcon(repository).serverPath(isDark: colorScheme == .dark)
    }

    var body: some View {
        Group {
            if let picture = path.flatMap({ icons?.cachedIcon(at: $0) }) ?? picture {
                Image(uiImage: picture)
                    .resizable()
                    .scaledToFit()
            } else {
                MaterialDesignIconsImage(
                    icon: MaterialDesignIcons(
                        serversideValueNamed: repository.type.iconName,
                        fallback: .packageVariantIcon
                    ),
                    size: size * 0.7
                )
                .foregroundStyle(Color.haPrimary)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
        .task(id: path) {
            picture = nil
            guard let path, let loaded = await icons?.icon(at: path), !Task.isCancelled else {
                return
            }
            picture = loaded
        }
    }
}

#Preview {
    HStack {
        MarketplaceRepositoryIconView(
            repository: MarketplaceRepository(id: "1", name: "Tide Clock", fullName: "a/b", type: .integration)
        )
        MarketplaceRepositoryIconView(
            repository: MarketplaceRepository(id: "2", name: "Nordic Night", fullName: "a/b", type: .theme),
            size: 48
        )
    }
}
