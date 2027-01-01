import HADashboardUIKit
import SFSafeSymbols
import SwiftUI

/// An item as a tile of a folder laid out as a grid: its picture, square or as tall as a poster,
/// its title under it, and a button to play it when it also opens.
struct DashboardMediaGridItem: View {
    @Environment(\.haRadii) private var radii
    @Environment(\.dashboardPanelStrings) private var strings
    let item: MediaBrowseItem
    let isPortrait: Bool
    let onPlay: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            DashboardMediaThumbnail(
                path: item.thumbnail,
                icon: item.mediaClass.icon,
                isCentered: item.mediaClass == .app || item.mediaClass == .directory
            )
            .aspectRatio(isPortrait ? 2.0 / 3.0 : 1, contentMode: .fit)
            .clipShape(RoundedRectangle(cornerRadius: radii(DesignSystem.CornerRadius.oneAndHalf)))
            .overlay(alignment: .bottomTrailing) {
                if item.canPlay, item.canExpand {
                    Button(action: onPlay) {
                        Image(systemSymbol: .playFill)
                            .font(.body.weight(.semibold))
                            .padding(DesignSystem.Spaces.oneAndHalf)
                            .background(.regularMaterial, in: Circle())
                    }
                    .buttonStyle(.plain)
                    .padding(DesignSystem.Spaces.one)
                    .accessibilityLabel(strings.mediaBrowserPlay)
                }
            }
            Text(item.title)
                .haFont(.subheadline)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .haTextStyle(.primary)
        }
    }
}

#Preview {
    DashboardMediaGridItem(item: DashboardMediaPreviewLibrary.albums.children[0], isPortrait: false) {}
        .frame(width: 160)
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
}
