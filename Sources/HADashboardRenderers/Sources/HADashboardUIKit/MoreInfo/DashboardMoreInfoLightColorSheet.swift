import HAKit
import SwiftUI

/// Picks a light's favourite colour on the light itself: the wheel for its colours, a slider for
/// its whites, each move sent to the light so that what is saved is what is seen in the room. The
/// app's side of the frontend's `dialog-light-color-favorite`.
struct DashboardMoreInfoLightColorSheet: View {
    private enum Mode: Hashable {
        case color
        case temperature
    }

    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var entity: DashboardEntityObservable
    @StateObject private var sender = DashboardControlValue()
    @State private var color: LightFavoriteColor?
    @State private var mode: Mode
    @State private var hue: Double = 0
    @State private var saturation: Double = 0
    @State private var kelvin: Double

    private let title: String
    private let initial: LightFavoriteColor?
    /// The colour the sheet opened with.
    private let started: LightFavoriteColor?
    private let onSave: (LightFavoriteColor) -> Void

    /// - Parameters:
    ///   - initial: The favourite being changed, which the light goes back to when the change is
    ///     cancelled. Without one the sheet starts from the colour the light has.
    init(
        entity: DashboardEntityObservable,
        title: String,
        initial: LightFavoriteColor?,
        onSave: @escaping (LightFavoriteColor) -> Void
    ) {
        self.entity = entity
        self.title = title
        self.initial = initial
        self.onSave = onSave
        let color = initial ?? entity.entity.flatMap(LightFavoriteColor.init(current:))
        self.started = color
        _color = State(initialValue: color)
        let supportsColor = entity.entity.map(LightColorRules.supportsColor) ?? false
        if case let .temperature(kelvin) = color {
            _mode = State(initialValue: .temperature)
            _kelvin = State(initialValue: Double(kelvin))
        } else {
            _mode = State(initialValue: supportsColor ? .color : .temperature)
            _kelvin = State(initialValue: entity.entity.map {
                LightColorRules.kelvin($0) ?? LightColorRules.kelvinRange($0).lowerBound
            } ?? LightColorRules.defaultKelvinRange.lowerBound)
            if let hs = color?.hueAndSaturation {
                _hue = State(initialValue: hs.hue)
                _saturation = State(initialValue: hs.saturation)
            }
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                if let light = entity.entity {
                    pickers(for: light)
                        .frame(maxWidth: .infinity)
                        .padding(DesignSystem.Spaces.three)
                }
            }
            .haThemedText()
            .haDialogSurface()
            .haThemedNavigationTitle()
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled(color != started)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    DashboardDismissButton(isNew: initial == nil, cancelTitle: context.strings.cancel) {
                        // The light goes back to the favourite that stays.
                        if let initial {
                            turnOn(initial)
                        }
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(context.strings.favoriteSave) {
                        if let color {
                            onSave(color)
                        }
                        dismiss()
                    }
                    .disabled(color == nil)
                }
            }
        }
        .haSoftTopEdge()
        .haDialogSheet()
    }

    @ViewBuilder
    private func pickers(for light: HAEntity) -> some View {
        VStack(spacing: DesignSystem.Spaces.four) {
            if LightColorRules.supportsColor(light), LightColorRules.supportsColorTemperature(light) {
                Picker(title, selection: $mode) {
                    Text(context.strings.favoriteColorMode).tag(Mode.color)
                    Text(context.strings.favoriteTemperatureMode).tag(Mode.temperature)
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            }
            switch mode {
            case .color:
                HAHSColorPicker(
                    hue: Binding(get: { hue }, set: { hue = $0; pickColor(for: light) }),
                    saturation: Binding(get: { saturation }, set: { saturation = $0; pickColor(for: light) }),
                    diameter: DesignSystem.StateControl.dialDiameter
                )
            case .temperature:
                let range = LightColorRules.kelvinRange(light)
                HAStateControlSlider(
                    value: Binding(get: { kelvin }, set: { newValue in
                        kelvin = newValue
                        pick(.temperature(kelvin: Int(newValue.rounded())))
                    }),
                    scale: HASliderScale(min: range.lowerBound, max: range.upperBound, inverted: true),
                    mode: .cursor,
                    track: .gradient(Self.gradient(range)),
                    color: context.presenter.color(entity: light),
                    showsHandle: false,
                    label: context.strings.favoriteTemperatureMode
                )
            }
            if let color {
                HStack(spacing: DesignSystem.Spaces.one) {
                    Circle()
                        .fill(color.color)
                        .overlay {
                            Circle().strokeBorder(Color(uiColor: .separator), lineWidth: color.isPale ? 1 : 0)
                        }
                        .frame(width: 24, height: 24)
                    Text(color.text)
                        .monospacedDigit()
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    private static func gradient(_ range: ClosedRange<Double>) -> Gradient {
        let gradient = HAColorTemperature.gradient(minKelvin: range.lowerBound, maxKelvin: range.upperBound)
        return Gradient(stops: gradient.stops.map { .init(color: $0.color, location: 1 - $0.location) })
    }

    private func pickColor(for light: HAEntity) {
        pick(LightFavoriteColor(hue: hue, saturation: saturation, for: light))
    }

    /// Takes a colour and shows it on the light once the finger rests.
    private func pick(_ picked: LightFavoriteColor) {
        color = picked
        sender.set(0) { _ in
            turnOn(picked)
        }
    }

    private func turnOn(_ color: LightFavoriteColor) {
        context.callService(
            domain: .light,
            service: .turnOn,
            entityId: entity.entityId,
            data: color.serviceData
        )
    }
}

#Preview {
    DashboardMoreInfoLightColorSheet(
        entity: DashboardPreviewFixtures.context.states.observable(for: "light.ceiling"),
        title: "Add favorite color",
        initial: nil
    ) { _ in }
        .environmentObject(DashboardPreviewFixtures.context)
}
