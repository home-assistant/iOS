import Shared
import SwiftUI

/// The views of a dashboard as a pill floating over the bottom of the screen: a tab for each, with
/// the icon it was given or its name. The tabs keep their size, and the pill scrolls sideways when
/// there are more of them than fit.
struct NativeDashboardViewPill: View {
    let views: [NativeDashboardViewChoice]
    let selection: String
    let onSelect: (String) -> Void

    private static let iconSize: CGFloat = 30

    var body: some View {
        ViewThatFits(in: .horizontal) {
            tabs
            ScrollView(.horizontal, showsIndicators: false) {
                tabs
            }
        }
        .modifier(NativeHomeGlassPill())
        .padding(.horizontal, DesignSystem.Spaces.two)
        .padding(.bottom, DesignSystem.Spaces.one)
    }

    private var tabs: some View {
        HStack(spacing: DesignSystem.Spaces.half) {
            ForEach(views) { view in
                Button {
                    onSelect(view.id)
                } label: {
                    Group {
                        if view.icon?.isEmpty == false {
                            NativeDashboardViewIcon(view: view, size: Self.iconSize)
                        } else {
                            Text(view.title ?? view.id)
                                .font(.subheadline.weight(.medium))
                                .lineLimit(1)
                        }
                    }
                    .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
                    .frame(minWidth: 44, minHeight: 44)
                    .background {
                        if view.id == selection {
                            Capsule().fill(Color.primary.opacity(0.12))
                        }
                    }
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .foregroundStyle(.primary)
                .accessibilityLabel(view.title ?? view.id)
                .accessibilityAddTraits(view.id == selection ? .isSelected : [])
            }
        }
        .padding(DesignSystem.Spaces.half)
        .fixedSize()
    }
}

#Preview {
    NativeDashboardViewPill(
        views: [
            NativeDashboardViewChoice(DashboardPreviewFixtures.overview),
            NativeDashboardViewChoice(DashboardPreviewFixtures.view(atPath: "areas-living_room")),
        ],
        selection: DashboardPreviewFixtures.overview.id,
        onSelect: { _ in }
    )
}
