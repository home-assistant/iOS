import HADashboardUIKit
import SFSafeSymbols
import SwiftUI

/// An item as a row of a folder laid out as a list: its picture or its class's icon, its title, and
/// a play button when it plays.
struct DashboardMediaListRow: View {
    @Environment(\.haRadii) private var radii
    @Environment(\.dashboardPanelStrings) private var strings
    let item: MediaBrowseItem
    /// Whether the row shows the item's own picture, as its folder's class asks.
    let showsImage: Bool
    /// Opens the item, or plays one that does not open.
    let onPick: () -> Void
    let onPlay: () -> Void

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            Button(action: onPick) {
                HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                    if showsImage, item.thumbnail != nil {
                        DashboardMediaThumbnail(path: item.thumbnail, icon: item.mediaClass.icon)
                            .frame(width: 44, height: 44)
                            .clipShape(RoundedRectangle(cornerRadius: radii(DesignSystem.CornerRadius.one)))
                    } else {
                        MaterialDesignIconsImage(icon: item.mediaClass.icon, size: 24)
                            .haTextStyle(.secondary)
                            .frame(width: 44, height: 44)
                    }
                    Text(item.title)
                        .lineLimit(2)
                        .haTextStyle(.primary)
                    Spacer(minLength: .zero)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            if item.canPlay {
                // Beside the row's own button: an item can open and play.
                Button(action: onPlay) {
                    Image(systemSymbol: .playCircle)
                        .font(.title3)
                        .foregroundStyle(Color.haPrimary)
                }
                .buttonStyle(.borderless)
                .accessibilityLabel(strings.mediaBrowserPlay)
            }
        }
        .haThemedFont()
    }
}

#Preview {
    List {
        ForEach(DashboardMediaPreviewLibrary.tracks.children) { item in
            DashboardMediaListRow(item: item, showsImage: false, onPick: {}, onPlay: {})
        }
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
