import Foundation

/// The sensor device classes whose state is a number, the frontend's
/// `SENSOR_NUMERIC_DEVICE_CLASSES` (`src/data/sensor_entity_constants.ts`, generated from core).
///
/// A sensor with one of these reads as a number even when it has neither a unit nor a state class.
public enum SensorNumericDeviceClass: String, CaseIterable, Hashable, Sendable {
    case absoluteHumidity = "absolute_humidity"
    case apparentPower = "apparent_power"
    case aqi
    case area
    case atmosphericPressure = "atmospheric_pressure"
    case battery
    case bloodGlucoseConcentration = "blood_glucose_concentration"
    case carbonDioxide = "carbon_dioxide"
    case carbonMonoxide = "carbon_monoxide"
    case conductivity
    case current
    case dataRate = "data_rate"
    case dataSize = "data_size"
    case distance
    case duration
    case energy
    case energyDistance = "energy_distance"
    case energyStorage = "energy_storage"
    case frequency
    case gas
    case humidity
    case illuminance
    case irradiance
    case moisture
    case monetary
    case nitrogenDioxide = "nitrogen_dioxide"
    case nitrogenMonoxide = "nitrogen_monoxide"
    case nitrousOxide = "nitrous_oxide"
    case ozone
    case ph
    case pm1
    case pm10
    case pm25
    case pm4
    case power
    case powerFactor = "power_factor"
    case precipitation
    case precipitationIntensity = "precipitation_intensity"
    case pressure
    case radon
    case reactiveEnergy = "reactive_energy"
    case reactivePower = "reactive_power"
    case signalStrength = "signal_strength"
    case soundPressure = "sound_pressure"
    case speed
    case sulphurDioxide = "sulphur_dioxide"
    case temperature
    case temperatureDelta = "temperature_delta"
    case volatileOrganicCompounds = "volatile_organic_compounds"
    case volatileOrganicCompoundsParts = "volatile_organic_compounds_parts"
    case voltage
    case volume
    case volumeFlowRate = "volume_flow_rate"
    case volumeStorage = "volume_storage"
    case water
    case weight
    case windDirection = "wind_direction"
    case windSpeed = "wind_speed"

    /// Whether a device class is one of these, the frontend's `isNumericSensorDeviceClass`
    /// (`src/data/sensor.ts`).
    public static func isNumeric(deviceClass: String?) -> Bool {
        deviceClass.flatMap(Self.init(rawValue:)) != nil
    }
}
