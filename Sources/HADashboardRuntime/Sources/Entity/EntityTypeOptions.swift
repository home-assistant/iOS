import Foundation

/// What a cover or a binary sensor can be shown as, in the groups the frontend offers them in:
/// its `OVERRIDE_DEVICE_CLASSES` and `computeDeviceClassOptions`.
public enum EntityTypeOptions {
    /// The device classes a user can pick, by domain, in groups of the same kind of thing.
    static let classes: [Domain: [[String]]] = [
        .cover: [
            ["awning", "blind", "curtain", "damper", "door", "garage", "gate", "shade", "shutter", "window"],
        ],
        .binarySensor: [
            ["lock"],
            ["window", "door", "garage_door", "opening"],
            ["battery", "battery_charging"],
            ["cold", "gas", "heat"],
            ["running", "motion", "moving", "occupancy", "presence", "vibration"],
            ["power", "plug", "light"],
            ["smoke", "safety", "glass_break", "sound", "problem", "tamper", "carbon_monoxide", "moisture"],
            ["connectivity"],
            ["update"],
        ],
    ]

    /// The classes to offer an entity of a domain: the ones of the same kind as what its
    /// integration says it is first, then the rest. Each list is in the order the frontend
    /// declares it: whoever shows them sorts them by the name they have in the user's language.
    public static func options(
        for domain: Domain,
        originalDeviceClass: String?
    ) -> (related: [String], others: [String]) {
        var related: [String] = []
        var others: [String] = []
        for group in classes[domain] ?? [] {
            if let originalDeviceClass, group.contains(originalDeviceClass) {
                related += group
            } else {
                others += group
            }
        }
        return (related, others)
    }
}
