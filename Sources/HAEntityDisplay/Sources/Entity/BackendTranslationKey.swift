import Foundation

/// The keys of the server's translations the frontend asks for when it displays an entity.
///
/// A translation is looked for from the most specific place to the least: under the entity's own
/// translation key in its integration, then under its device class in its domain, then under the
/// domain's default (`_`).
public enum BackendTranslationKey {
    /// The device class segment of a translation that applies whatever the device class.
    public static let defaultDeviceClass = "_"

    /// `component.<platform>.entity.<domain>.<translation_key>.state.<state>`
    public static func entityState(platform: String?, domain: String, translationKey: String, state: String) -> String {
        "\(entity(platform, domain, translationKey)).state.\(state)"
    }

    /// `component.<platform>.entity.<domain>.<translation_key>.unit_of_measurement`
    public static func entityUnitOfMeasurement(platform: String?, domain: String, translationKey: String) -> String {
        "\(entity(platform, domain, translationKey)).unit_of_measurement"
    }

    /// `component.<platform>.entity.<domain>.<translation_key>.state_attributes.<attribute>.state.<value>`
    public static func entityAttributeState(
        platform: String?,
        domain: String,
        translationKey: String,
        attribute: String,
        value: String
    ) -> String {
        "\(entity(platform, domain, translationKey)).state_attributes.\(attribute).state.\(value)"
    }

    /// `component.<platform>.entity.<domain>.<translation_key>.state_attributes.<attribute>.name`
    public static func entityAttributeName(
        platform: String?,
        domain: String,
        translationKey: String,
        attribute: String
    ) -> String {
        "\(entity(platform, domain, translationKey)).state_attributes.\(attribute).name"
    }

    /// `component.<domain>.entity_component.<device_class>.state.<state>`
    public static func componentState(
        domain: String,
        deviceClass: String = defaultDeviceClass,
        state: String
    ) -> String {
        "\(component(domain, deviceClass)).state.\(state)"
    }

    /// `component.<domain>.entity_component.<device_class>.name`
    public static func componentName(domain: String, deviceClass: String) -> String {
        "\(component(domain, deviceClass)).name"
    }

    /// `component.<domain>.entity_component.<device_class>.state_attributes.<attribute>.state.<value>`
    public static func componentAttributeState(
        domain: String,
        deviceClass: String = defaultDeviceClass,
        attribute: String,
        value: String
    ) -> String {
        "\(component(domain, deviceClass)).state_attributes.\(attribute).state.\(value)"
    }

    /// `component.<domain>.entity_component.<device_class>.state_attributes.<attribute>.name`
    public static func componentAttributeName(
        domain: String,
        deviceClass: String = defaultDeviceClass,
        attribute: String
    ) -> String {
        "\(component(domain, deviceClass)).state_attributes.\(attribute).name"
    }

    private static func entity(_ platform: String?, _ domain: String, _ translationKey: String) -> String {
        // A registry entry without a platform reads "undefined" in the frontend's template string.
        "component.\(platform ?? "undefined").entity.\(domain).\(translationKey)"
    }

    private static func component(_ domain: String, _ deviceClass: String) -> String {
        "component.\(domain).entity_component.\(deviceClass)"
    }
}
