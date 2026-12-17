import SwiftUI

/// What stands where a card feature would be while the app has no native control for it: its
/// type, in the room the control would take. A tap says so in full.
struct DashboardUnsupportedFeatureView: View {
    @EnvironmentObject private var context: DashboardContext

    /// The feature's `type`, as its configuration writes it.
    let type: String

    var body: some View {
        HAFeaturePlaceholder(title: type, accessibilityLabel: context.strings.featureNotAvailable(type)) {
            context.perform(.unsupportedFeature(type: type))
        }
    }
}

#Preview {
    DashboardUnsupportedFeatureView(type: "climate-hvac-modes")
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
}
