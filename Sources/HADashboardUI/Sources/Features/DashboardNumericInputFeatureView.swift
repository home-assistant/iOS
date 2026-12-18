import HAKit
import SwiftUI

/// A number's value as a slider, or as minus and plus buttons around it: the app's side of the
/// frontend's `hui-numeric-input-card-feature`, for a `number` or an `input_number`.
struct DashboardNumericInputFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    private let feature: HADashboardCardFeature
    @StateObject private var control = DashboardControlValue()

    init(feature: HADashboardCardFeature, entity: DashboardEntityObservable) {
        self.feature = feature
        self.entity = entity
    }

    var body: some View {
        if let state = entity.entity,
           let domain = Domain(rawValue: state.domain), domain == .number || domain == .inputNumber {
            let attributes = DashboardEntityAttributes(state)
            let step = attributes.number("step") ?? 1
            let scale = HASliderScale(
                min: attributes.number("min") ?? 0,
                max: attributes.number("max") ?? 100,
                step: step
            )
            let value = Double(state.state)
            let isDisabled = state.state == Domain.State.unavailable.rawValue
            let binding = Binding(
                get: { control.value },
                set: { newValue in
                    control.set(newValue) { value in
                        context.callService(
                            domain: domain,
                            service: .setValue,
                            entityId: state.entityId,
                            data: ["value": .number(value)]
                        )
                    }
                }
            )
            Group {
                if feature.style == .buttons {
                    HAControlNumberButtons(
                        value: binding,
                        scale: scale,
                        unit: attributes.string("unit_of_measurement"),
                        fractionLength: Self.fractionLength(of: step),
                        isDisabled: isDisabled,
                        label: context.presenter.name(entityId: state.entityId, entity: state),
                        height: DashboardCardFeaturesView.height
                    )
                } else {
                    HAControlSlider(
                        value: binding,
                        scale: scale,
                        showsHandle: true,
                        isDisabled: isDisabled,
                        label: context.presenter.name(entityId: state.entityId, entity: state),
                        tint: context.presenter.color(entity: state),
                        trackColor: context.presenter.color(entity: state),
                        thickness: DashboardCardFeaturesView.height
                    )
                }
            }
            .onAppear { control.sync(value ?? scale.min) }
            .onChange(of: value) { control.sync($0 ?? scale.min) }
        }
    }

    /// The decimals a step needs: none for 1, one for 0.5, two for 0.25.
    static func fractionLength(of step: Double) -> Int {
        var length = 0
        var scaled = step
        while length < 4, scaled.rounded() != scaled {
            scaled *= 10
            length += 1
        }
        return length
    }
}

#Preview {
    DashboardNumericInputFeatureView(
        feature: HADashboardCardFeature(type: "numeric-input"),
        entity: DashboardPreviewFixtures.context.states.observable(for: "input_number.volume")
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
