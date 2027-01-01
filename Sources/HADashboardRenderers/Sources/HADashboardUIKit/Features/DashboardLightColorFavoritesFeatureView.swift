import SwiftUI

/// A light's favourite colours as a row of pills, each setting the light to it: the app's side of
/// the frontend's `hui-light-color-favorites-card-feature`.
///
/// The favourites are the ones saved in the light's settings, else the defaults for what it can
/// do; the row shows as many as fit.
struct DashboardLightColorFavoritesFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    /// The light's registry entry, once read.
    @State private var entry: HADashboardValue?
    @State private var width: CGFloat = .zero

    /// `PILL_GAP` and `PILL_MIN_SIZE`.
    private static let gap: CGFloat = 8
    private static let minimumWidth: CGFloat = 32

    init(entity: DashboardEntityObservable) {
        self.entity = entity
    }

    var body: some View {
        if let state = entity.entity, LightColorRules.supportsFavoriteColors(state) {
            let favorites = LightFavoriteColor.favorites(entry: entry, light: state)
            let visible = Int(((width + Self.gap) / (Self.minimumWidth + Self.gap)).rounded(.down))
            let isDisabled = state.state == Domain.State.unavailable.rawValue
            HStack(spacing: Self.gap) {
                ForEach(Array(favorites.prefix(max(visible, 0)).enumerated()), id: \.element.id) { index, favorite in
                    HAFavoriteColorButton(
                        color: favorite.color,
                        isPale: favorite.isPale,
                        label: context.strings.lightFavoriteColor(index + 1),
                        isDisabled: isDisabled
                    ) {
                        context.callService(
                            domain: .light,
                            service: .turnOn,
                            entityId: state.entityId,
                            data: favorite.serviceData
                        )
                    }
                    .frame(minWidth: Self.minimumWidth, maxWidth: .infinity)
                }
            }
            .frame(maxWidth: .infinity, minHeight: DashboardCardFeaturesView.height, alignment: .leading)
            .frame(height: DashboardCardFeaturesView.height)
            .onGeometryChange(for: CGFloat.self, of: \.size.width) { width = $0 }
            .task(id: entity.entityId) {
                entry = await context.loadEntitySettings(entity.entityId)
            }
        }
    }
}

#Preview {
    DashboardLightColorFavoritesFeatureView(
        entity: DashboardPreviewFixtures.context.states.observable(for: "light.ceiling")
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
