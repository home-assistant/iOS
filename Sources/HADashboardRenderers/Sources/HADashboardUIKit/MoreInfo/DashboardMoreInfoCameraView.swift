import HAKit
import SwiftUI

/// The details of a camera: what it sees, as wide as the sheet. The app's side of the frontend's
/// `more-info-camera`, whose `ha-camera-player` plays the camera's stream.
///
/// The stream is played by whoever hosts the dashboard
/// (``SwiftUI/EnvironmentValues/dashboardCameraStream``). Without one, the camera's still is
/// shown and fetched again every few seconds while the details are open.
struct DashboardMoreInfoCameraView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardCameraStream) private var stream
    @State private var image: UIImage?

    let entity: HAEntity

    /// How often the still is fetched again: often enough to follow what moves, not so often that
    /// a slow camera is asked for a new picture before it has sent the last.
    static let refreshInterval: Duration = .seconds(2)

    var body: some View {
        if let stream {
            stream(entity.entityId)
                .frame(maxWidth: .infinity)
        } else {
            Group {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity)
                } else {
                    // Where the picture will be, at the proportions of most cameras'.
                    Color.haNeutralQuietFill
                        .aspectRatio(16 / 9, contentMode: .fit)
                        .overlay {
                            MaterialDesignIconsImage(icon: .cctvIcon, size: 32)
                                .haSecondaryText()
                        }
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(context.presenter.name(entityId: entity.entityId, entity: entity))
            .accessibilityAddTraits(.isImage)
            .task(id: entity.entityId) {
                while !Task.isCancelled {
                    if let loaded = await context.loadImage(.camera(entityId: entity.entityId)) {
                        image = loaded
                    }
                    try? await Task.sleep(for: Self.refreshInterval)
                }
            }
        }
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("light.ceiling") {
        DashboardMoreInfoCameraView(entity: entity)
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
