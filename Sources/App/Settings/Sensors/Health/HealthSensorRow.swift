#if os(iOS) && !targetEnvironment(macCatalyst)
import Shared
import SwiftUI

struct HealthSensorRow: View {
    let metric: HealthKitMetric
    /// Latest reported value, when there is one. Falls back to the unit so the row still says what the
    /// sensor would report once it's enabled.
    let stateDescription: String?
    @Binding var isEnabled: Bool

    private var icon: UIImage {
        MaterialDesignIcons(serversideValueNamed: metric.icon)
            .settingsIcon(for: UITraitCollection.current)
    }

    private var subtitle: String? {
        guard isEnabled else { return L10n.SettingsSensors.disabledStateReplacement }
        return stateDescription ?? metric.unit
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            Toggle(isOn: $isEnabled) {
                HStack(spacing: DesignSystem.Spaces.two) {
                    Image(uiImage: icon)
                        .renderingMode(.template)
                        .foregroundColor(isEnabled ? .accentColor : .secondary)
                    VStack(alignment: .leading) {
                        HStack(spacing: DesignSystem.Spaces.one) {
                            Text(metric.name)
                                .foregroundColor(isEnabled ? .primary : .secondary)
                            if SensorLabs.isLabs(uniqueID: metric.uniqueID) {
                                LabsLabel()
                            }
                        }
                        VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                            if let subtitle {
                                Text(subtitle)
                                    .foregroundColor(.secondary)
                                    .font(.subheadline)
                            }
                            // A fact about the sensor rather than a warning, so it stays even while
                            // the sensor is off: it says why the row might read unavailable once on.
                            if metric.requiresAppleWatch {
                                SensorNoteBadge.requiresAppleWatch
                            }
                        }
                    }
                }
            }
            // A footer under the row rather than under the section: it explains this one sensor, and the
            // section holds every sleep sensor.
            if let footer = metric.footer {
                Text(footer.text)
                    .foregroundColor(.secondary)
                    .font(DesignSystem.Font.footnote)
            }
        }
    }
}

#Preview {
    List {
        HealthSensorRow(metric: .restingHeartRate, stateDescription: "62 bpm", isEnabled: .constant(true))
        HealthSensorRow(metric: .restingHeartRate, stateDescription: nil, isEnabled: .constant(false))
        if let inBed = HealthKitMetric.metric(uniqueID: "health_sleep_in_bed") {
            HealthSensorRow(metric: inBed, stateDescription: "unavailable", isEnabled: .constant(true))
        }
        if let standHours = HealthKitMetric.metric(uniqueID: "health_apple_stand_hours") {
            HealthSensorRow(metric: standHours, stateDescription: "10 hours", isEnabled: .constant(true))
        }
        if let mindful = HealthKitMetric.metric(uniqueID: "health_mindful_minutes") {
            HealthSensorRow(metric: mindful, stateDescription: "12 min", isEnabled: .constant(true))
        }
    }
}
#endif
