import HAKit
import SwiftUI

/// The `entity` badge: an entity's icon beside a line about it, under an optional small label.
struct DashboardEntityBadgeView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    @State private var picture: UIImage?

    private let badge: HADashboardEntityBadge

    init(badge: HADashboardEntityBadge, entity: DashboardEntityObservable) {
        self.badge = badge
        self.entity = entity
    }

    var body: some View {
        let presenter = context.presenter
        if let state = entity.entity {
            // An empty content leaves the icon alone, and a label has nothing to sit over.
            let showsContent = badge.content != .hidden
            let content = showsContent
                ? presenter.text(
                    badge.content,
                    // What the domain says about itself by default: a light's brightness, a
                    // cover's position, as on a tile.
                    defaultParts: DashboardEntityPresenter.defaultStateParts(forDomain: state.domain),
                    entityId: badge.entity,
                    entity: state
                )
                : nil
            let label = showsContent
                ? badge.label.flatMap { label in
                    presenter.text(label, defaultParts: [], entityId: badge.entity, entity: state)
                }
                : nil
            HABadge(
                icon: badge.showsIcon ? presenter
                    .icon(entityId: badge.entity, entity: state, override: badge.icon) : nil,
                label: label,
                color: presenter.entityBadgeColor(entity: state, override: badge.color),
                iconOnly: !showsContent || content == nil,
                image: badge.showsIcon ? picture.map(Image.init(uiImage:)) : nil,
                action: { context.run(
                    badge.tapAction,
                    entityId: badge.entity,
                    fallback: .moreInfo(entityId: nil),
                    doubleTap: badge.doubleTapAction
                ) }
            ) {
                Text(content ?? "")
            }
            .haHoldAction(context.hold(badge.holdAction, entityId: badge.entity), isOverButton: true)
            .accessibilityLabel(
                [presenter.name(entityId: badge.entity, entity: state), content].compactMap { $0 }
                    .joined(separator: ", ")
            )
            .task(id: picturePath(of: state)) {
                guard let path = picturePath(of: state) else {
                    picture = nil
                    return
                }
                picture = await context.loadImage(.serverPath(path))
            }
        } else {
            // As in the frontend: the badge says which entity it could not find.
            HABadge(
                context.strings.entityNotFound,
                icon: .alertCircleIcon,
                label: badge.entity,
                color: FrontendColors.errorColor.color
            )
        }
    }

    /// The entity's picture, when the badge asks for it and the entity has one.
    private func picturePath(of entity: HAEntity) -> String? {
        badge.showsEntityPicture ? entity.attributes.dictionary["entity_picture"] as? String : nil
    }
}

#Preview {
    HStack {
        if let badge = HADashboardEntityBadge(value: ["entity": "sensor.living_room_temperature", "color": "red"]) {
            DashboardEntityBadgeView(
                badge: badge,
                entity: DashboardPreviewFixtures.context.states.observable(for: "sensor.living_room_temperature")
            )
        }
        if let badge = HADashboardEntityBadge(value: ["entity": "light.ceiling", "show_name": true]) {
            DashboardEntityBadgeView(
                badge: badge,
                entity: DashboardPreviewFixtures.context.states.observable(for: "light.ceiling")
            )
        }
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
