#if os(iOS) && !targetEnvironment(macCatalyst)
import Foundation

public extension HealthKitMetric {
    /// Identifier standing in for the State of Mind type, which has no quantity or category
    /// identifier of its own.
    static let stateOfMindIdentifier = "HKDataTypeStateOfMind"

    /// The metrics still in Labs, see `SensorLabs`. Each one also appears in its category.
    static let labsMetrics: [HealthKitMetric] = [
        HealthKitMetric(
            uniqueID: "health_environmental_audio_exposure",
            identifier: "HKQuantityTypeIdentifierEnvironmentalAudioExposure",
            name: "Environmental Sound Level",
            icon: "mdi:ear-hearing",
            requiresAppleWatch: true,
            unit: "dB",
            queryUnit: .decibelSoundPressureLevel,
            aggregation: .mostRecent,
            category: .hearing,
            deviceClass: .soundPressure,
            stateClass: .measurement,
            lookbackDays: 1,
            decimalPlaces: 0,
            availableFromIOS: 13
        ),
        HealthKitMetric(
            uniqueID: "health_headphone_audio_exposure",
            identifier: "HKQuantityTypeIdentifierHeadphoneAudioExposure",
            name: "Headphone Audio Level",
            icon: "mdi:headphones",
            unit: "dB",
            queryUnit: .decibelSoundPressureLevel,
            aggregation: .mostRecent,
            category: .hearing,
            deviceClass: .soundPressure,
            stateClass: .measurement,
            lookbackDays: 1,
            decimalPlaces: 0,
            availableFromIOS: 13
        ),
        HealthKitMetric(
            uniqueID: "health_walking_steadiness",
            identifier: "HKQuantityTypeIdentifierAppleWalkingSteadiness",
            name: "Walking Steadiness",
            icon: "mdi:human-cane",
            unit: "%",
            queryUnit: .percent,
            aggregation: .mostRecent,
            category: .activity,
            stateClass: .measurement,
            // iOS works steadiness out about once a week.
            lookbackDays: 14,
            scale: 100,
            decimalPlaces: 0,
            availableFromIOS: 15
        ),
        HealthKitMetric(
            uniqueID: "health_time_in_daylight",
            identifier: "HKQuantityTypeIdentifierTimeInDaylight",
            name: "Time in Daylight",
            icon: "mdi:weather-sunny",
            requiresAppleWatch: true,
            unit: "min",
            queryUnit: .minute,
            aggregation: .cumulativeSum,
            category: .activity,
            deviceClass: .duration,
            stateClass: .totalIncreasing,
            decimalPlaces: 0,
            availableFromIOS: 17
        ),
        HealthKitMetric(
            uniqueID: "health_number_of_times_fallen",
            identifier: "HKQuantityTypeIdentifierNumberOfTimesFallen",
            name: "Falls",
            icon: "mdi:human-handsdown",
            requiresAppleWatch: true,
            unit: "falls",
            queryUnit: .count,
            aggregation: .cumulativeSum,
            category: .vitals,
            stateClass: .totalIncreasing,
            decimalPlaces: 0,
            availableFromIOS: 13
        ),
        HealthKitMetric(
            uniqueID: "health_sleeping_wrist_temperature",
            identifier: "HKQuantityTypeIdentifierAppleSleepingWristTemperature",
            name: "Sleeping Wrist Temperature",
            icon: "mdi:thermometer",
            requiresAppleWatch: true,
            unit: "°C",
            queryUnit: .degreeCelsius,
            aggregation: .mostRecent,
            category: .vitals,
            deviceClass: .temperature,
            stateClass: .measurement,
            lookbackDays: 2,
            availableFromIOS: 16
        ),
        HealthKitMetric(
            uniqueID: "health_mindful_minutes",
            identifier: "HKCategoryTypeIdentifierMindfulSession",
            name: "Mindful Minutes",
            icon: "mdi:meditation",
            unit: "min",
            queryUnit: .minute,
            aggregation: .categoryDuration,
            category: .mindfulness,
            deviceClass: .duration,
            stateClass: .totalIncreasing,
            decimalPlaces: 0
        ),
        HealthKitMetric(
            uniqueID: "health_state_of_mind",
            identifier: stateOfMindIdentifier,
            name: "State of Mind",
            icon: "mdi:emoticon-outline",
            // Valence, from -1 for very unpleasant to 1 for very pleasant.
            unit: nil,
            queryUnit: .count,
            aggregation: .stateOfMindValence,
            category: .mindfulness,
            stateClass: .measurement,
            lookbackDays: 1,
            availableFromIOS: 18
        ),
    ]
}
#endif
