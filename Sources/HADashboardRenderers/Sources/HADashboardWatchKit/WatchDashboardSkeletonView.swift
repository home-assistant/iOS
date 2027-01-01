#if os(watchOS)
import SwiftUI

/// Stands in for a dashboard that has yet to be read: tiles with nothing on them, where its own will be.
///
/// It goes where the dashboard will, under the same header, so that little moves when the dashboard takes
/// its place.
public struct WatchDashboardSkeletonView: View {
    @Environment(\.accessibilityReduceMotion) private var reducesMotion
    @State private var isDimmed = false
    private let label: String

    private static let tiles = 3
    private static let platter = Color.white.opacity(0.14)
    private static let ink = Color.white.opacity(0.16)
    private static let dimmedOpacity = 0.45
    private static let pulseDuration: TimeInterval = 0.9

    /// - Parameter label: what assistive technologies say in its place, like "Loading".
    public init(label: String) {
        self.label = label
    }

    public var body: some View {
        VStack(spacing: WatchDashboardMetrics.cardSpacing) {
            HStack(spacing: WatchDashboardMetrics.cardSpacing) {
                ForEach(0 ..< WatchDashboardMetrics.columns, id: \.self) { _ in
                    compactTile
                }
            }
            ForEach(0 ..< Self.tiles, id: \.self) { _ in
                tile
            }
        }
        .opacity(isDimmed && !reducesMotion ? Self.dimmedOpacity : 1)
        .animation(
            reducesMotion ? nil : .easeInOut(duration: Self.pulseDuration).repeatForever(autoreverses: true),
            value: isDimmed
        )
        .onAppear {
            isDimmed = true
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
    }

    private var compactTile: some View {
        VStack(alignment: .leading, spacing: 4) {
            Circle()
                .fill(Self.ink)
                .frame(width: WatchDashboardMetrics.iconSize, height: WatchDashboardMetrics.iconSize)
            Spacer(minLength: 0)
            line(width: 56, height: 9)
            line(width: 34, height: 7)
        }
        .padding(10)
        .frame(maxWidth: .infinity, minHeight: WatchDashboardMetrics.compactTileHeight, alignment: .leading)
        .background(Self.platter, in: platterShape)
    }

    private var tile: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(Self.ink)
                .frame(width: WatchDashboardMetrics.iconCircleSize, height: WatchDashboardMetrics.iconCircleSize)
            VStack(alignment: .leading, spacing: 6) {
                line(width: 88, height: 10)
                line(width: 48, height: 8)
            }
            Spacer(minLength: 0)
        }
        .padding(8)
        .frame(maxWidth: .infinity, minHeight: WatchDashboardMetrics.tileHeight)
        .background(Self.platter, in: platterShape)
    }

    private var platterShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: WatchDashboardMetrics.cornerRadius, style: .continuous)
    }

    private func line(width: CGFloat, height: CGFloat) -> some View {
        Capsule()
            .fill(Self.ink)
            .frame(width: width, height: height)
    }
}

#Preview {
    ScrollView {
        WatchDashboardSkeletonView(label: "Loading")
    }
}
#endif
