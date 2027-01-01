#if os(tvOS)
import SwiftUI

/// A camera, or an entity that has a picture, with its name over it.
struct TVPictureEntityCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    @State private var picture: UIImage?

    private let card: HADashboardPictureEntityCard
    /// How often a camera's frame is read again: the frontend's, for one that is not streaming.
    private static let cameraInterval: Duration = .seconds(10)
    private static let aspectRatio: CGFloat = 16 / 9

    init(card: HADashboardPictureEntityCard, entity: DashboardEntityObservable) {
        self.card = card
        self.entity = entity
    }

    var body: some View {
        let presenter = context.presenter
        let state = entity.entity
        let name = presenter.text(card.name, defaultParts: [], entityId: card.entity, entity: state)
            ?? presenter.name(entityId: card.entity, entity: state)
        Button {
            context.run(card.tapAction, entityId: card.entity, fallback: .moreInfo(entityId: nil))
        } label: {
            Color.black
                .aspectRatio(Self.aspectRatio, contentMode: .fit)
                .overlay {
                    if let picture {
                        Image(uiImage: picture)
                            .resizable()
                            .scaledToFill()
                    }
                }
                .overlay(alignment: .bottom) {
                    HStack {
                        if card.showsName {
                            Text(name)
                        }
                        Spacer(minLength: 0)
                        if card.showsState, let state {
                            Text(presenter.stateText(state))
                        }
                    }
                    .font(.system(size: 27, weight: .medium))
                    .foregroundStyle(.white)
                    .padding(20)
                    .background(.black.opacity(0.45))
                }
        }
        .buttonStyle(TVCardButtonStyle())
        .serverPicture(source, refreshedEvery: camera == nil ? nil : Self.cameraInterval, into: $picture)
        .accessibilityLabel(name)
    }

    private var camera: String? {
        card.cameraImage ?? (DashboardEntityState.domain(of: card.entity) == Domain.camera.rawValue ? card.entity : nil)
    }

    private var source: DashboardImageSource? {
        if let camera {
            return .camera(entityId: camera)
        }
        return (card.imageSource?.source ?? entity.entity?.attributes.dictionary["entity_picture"] as? String)
            .map(DashboardImageSource.serverPath)
    }
}

#Preview {
    if let card = HADashboardPictureEntityCard(value: ["entity": "light.ceiling"]) {
        TVPictureEntityCardView(
            card: card,
            entity: TVDashboardPreviewFixtures.context.states.observable(for: "light.ceiling")
        )
        .padding(80)
        .environmentObject(TVDashboardPreviewFixtures.context)
    }
}
#endif
