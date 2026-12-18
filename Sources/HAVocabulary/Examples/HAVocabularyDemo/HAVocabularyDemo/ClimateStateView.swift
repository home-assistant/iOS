import HAVocabulary
import SwiftUI

/// A thermostat read with `ClimateControlState`: what it reports, what it can do, and a target
/// temperature kept inside the entity's range.
struct ClimateStateView: View {
    @State private var climate = ClimateControlState(state: "heat", attributes: DemoFixtures.thermostat)

    var body: some View {
        List {
            Section {
                LabeledContent("Mode", value: ClimateControlState.displayName(forMode: climate.hvacMode))
                LabeledContent(
                    "Action",
                    value: climate.hvacAction.map(ClimateControlState.displayName(forMode:)) ?? "None"
                )
                LabeledContent(
                    "Current",
                    value: climate.currentTemperature.map(ClimateControlState.formatTemperature) ?? "None"
                )
                LabeledContent(
                    "Humidity",
                    value: climate.currentHumidity.map(ClimateControlState.formatHumidity) ?? "None"
                )
            } header: {
                Text("State")
            }
            Section {
                Stepper(value: Binding(
                    get: { climate.targetTemperature ?? climate.minTemperature },
                    set: { climate.targetTemperature = climate.clampTemperature($0) }
                ), step: climate.temperatureStep) {
                    LabeledContent(
                        "Target",
                        value: ClimateControlState
                            .formatTemperature(climate.targetTemperature ?? climate.minTemperature)
                    )
                }
                LabeledContent(
                    "Range",
                    value: "\(ClimateControlState.formatTemperature(climate.minTemperature)) to "
                        + ClimateControlState.formatTemperature(climate.maxTemperature)
                )
            } header: {
                Text("Target temperature")
            } footer: {
                Text("The stepper goes through clampTemperature, so it stops at the entity's minimum and maximum.")
            }
            Section {
                LabeledContent(
                    "HVAC modes",
                    value: climate.hvacModes.map(ClimateControlState.displayName(forMode:))
                        .joined(separator: ", ")
                )
                LabeledContent(
                    "Fan modes",
                    value: climate.supportsFanMode ? climate.fanModes
                        .map(ClimateControlState.displayName(forMode:)).joined(separator: ", ") : "Not supported"
                )
                LabeledContent(
                    "Presets",
                    value: climate.supportsPresetMode ? climate.presetModes
                        .map(ClimateControlState.displayName(forMode:)).joined(separator: ", ") : "Not supported"
                )
                LabeledContent("Swing", value: climate.supportsSwingMode ? "Supported" : "Not supported")
                LabeledContent(
                    "Target range",
                    value: climate.supportsTargetTemperatureRange ? "Supported" : "Not supported"
                )
                LabeledContent("Target humidity", value: climate.supportsTargetHumidity ? "Supported" : "Not supported")
            } header: {
                Text("What it can do")
            }
        }
        .navigationTitle("Thermostat")
    }
}

#Preview {
    NavigationStack {
        ClimateStateView()
    }
}
