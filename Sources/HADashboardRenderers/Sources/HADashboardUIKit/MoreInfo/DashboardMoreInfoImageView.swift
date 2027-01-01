import HAKit
import SwiftUI

/// The details of an image entity: its row, then its picture at its own proportions. The app's
/// side of the frontend's `more-info-image`, under the `state-card-content` every entity without
/// a new design has.
///
/// The picture's address changes with the entity's state, which is when the picture last
/// changed, so a new picture is fetched as soon as there is one.
struct DashboardMoreInfoImageView: View {
    @EnvironmentObject private var context: DashboardContext
    @State private var image: UIImage?

    let entity: HAEntity
    let now: Date

    var body: some View {
        let path = ImageEntityPicture.path(of: entity)
        VStack(spacing: DesignSystem.Spaces.two) {
            DashboardMoreInfoStateView(entity: entity, now: now)
            if path != nil {
                Group {
                    if let image {
                        // `img { max-width: 100% }`, in the middle of the dialog.
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: image.size.width)
                            .frame(maxWidth: .infinity)
                    } else {
                        HAPicturePlaceholder(minHeight: 180)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(context.presenter.name(entityId: entity.entityId, entity: entity))
                .accessibilityAddTraits(.isImage)
            }
        }
        .task(id: path) {
            guard let path else {
                image = nil
                return
            }
            let loaded = await context.loadImage(.serverPath(path))
            // The picture before is not this one's when it cannot be had.
            if !Task.isCancelled {
                image = loaded
            }
        }
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("sensor.living_room_temperature") {
        DashboardMoreInfoImageView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
