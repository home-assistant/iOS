import SwiftUI

/// A slider that sends a cover or a valve to a position, or turns a cover's slats: the app's side
/// of the frontend's `hui-cover-position-card-feature`, `hui-cover-tilt-position-card-feature` and
/// `hui-valve-position-card-feature`.
///
/// The track runs inverted, as the frontend's does: the bar is the part that is closed. A closed
/// cover's slider keeps its open colour, so it does not look as if it could not be used.
struct DashboardPositionSliderFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    @StateObject private var control = DashboardControlValue()
    private let slider: PositionSliderFeature

    init(slider: PositionSliderFeature, entity: DashboardEntityObservable) {
        self.slider = slider
        self.entity = entity
    }

    var body: some View {
        if let state = entity.entity, slider.supports(state) {
            let value = slider.value(of: state)
            let color = context.presenter.color(entity: state, inactiveAs: CoverState.open.rawValue)
            HAControlSlider(
                value: Binding(
                    get: { control.value },
                    set: { newValue in
                        control.set(newValue) { value in
                            context.callService(
                                domain: slider.domain,
                                service: slider.service,
                                entityId: entity.entityId,
                                data: slider.data(for: value)
                            )
                        }
                    }
                ),
                scale: HASliderScale(min: 0, max: 100, step: 1, inverted: true),
                // A position fills the track with a grip on the bar; a tilt rides a cursor over
                // slats at 60%.
                mode: slider.isTilt ? .cursor : .start,
                showsHandle: !slider.isTilt,
                isDisabled: slider.isDisabled(state),
                label: context.presenter.attributeName(slider.attribute, of: state),
                trackGradient: slider.isTilt ? HAControlSlider.tiltSlats(color: color.opacity(0.6)) : nil,
                tint: color,
                trackColor: color,
                thickness: DashboardCardFeaturesView.height
            )
            .onAppear { control.sync(value) }
            .onChange(of: value) { control.sync($0) }
        }
    }
}

#Preview {
    VStack {
        if let position = PositionSliderFeature(kind: .coverPosition) {
            DashboardPositionSliderFeatureView(
                slider: position,
                entity: DashboardPreviewFixtures.context.states.observable(for: "cover.blinds")
            )
        }
        if let tilt = PositionSliderFeature(kind: .coverTiltPosition) {
            DashboardPositionSliderFeatureView(
                slider: tilt,
                entity: DashboardEntityObservable(
                    entityId: "cover.slats",
                    entity: DashboardPreviewFixtures.entity("cover.slats", "open", [
                        "supported_features": 128,
                        "current_tilt_position": 30,
                    ])
                )
            )
        }
    }
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
