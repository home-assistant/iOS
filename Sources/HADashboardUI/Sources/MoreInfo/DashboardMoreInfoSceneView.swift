import HAKit
import SwiftUI

/// The details of something that is run rather than switched (a scene, a script, a button): its
/// name and one button. The app's side of the frontend's `more-info-scene` and its siblings.
struct DashboardMoreInfoSceneView: View {
    @EnvironmentObject private var context: DashboardContext

    let entity: HAEntity
    let now: Date

    var body: some View {
        HAMoreInfoScene(
            name: context.presenter.name(entityId: entity.entityId, entity: entity),
            icon: context.presenter.icon(entityId: entity.entityId, entity: entity),
            color: context.presenter.color(entity: entity),
            lastChanged: entity.lastChanged,
            now: now,
            unavailableState: entity.state == "unavailable" ? context.presenter.stateText(entity) : nil,
            actionLabel: {
                switch entity.domain {
                case "script": context.strings.run
                case "button", "input_button": context.strings.press
                default: HADesignSystemEnvironment.current.strings.sceneActivate
                }
            }(),
            usesControlButton: entity.domain == Domain.button.rawValue
                || entity.domain == Domain.inputButton.rawValue,
            onActivate: {
                // The domain's main action: activate a scene, run a script, press a button.
                context.perform(.toggle(entityId: entity.entityId))
            }
        )
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.entity("scene.movie_night", "2026-12-15T18:00:00+00:00", [
        "friendly_name": "Movie night",
    ]) {
        DashboardMoreInfoSceneView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
