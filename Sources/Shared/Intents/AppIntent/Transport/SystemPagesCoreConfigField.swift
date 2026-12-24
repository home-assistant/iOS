import Foundation

/// What of the server's own setup (`config/core/update`) the system's pages change: the home's
/// information, from its page, and the addresses the server tells other devices, from the
/// network's.
///
/// These are the only fields ``SystemPagesAppIntent`` sends that command with.
public enum SystemPagesCoreConfigField: String, CaseIterable, Sendable {
    case locationName = "location_name"
    case latitude
    case longitude
    case elevation
    case radius
    case unitSystem = "unit_system"
    case timeZone = "time_zone"
    case currency
    case country
    case language
    case updateUnits = "update_units"
    case externalURL = "external_url"
    case internalURL = "internal_url"

    /// Whether the field is one of the addresses, which are saved together and alone.
    public var isAddress: Bool {
        self == .externalURL || self == .internalURL
    }

    /// Whether a change is one the pages make: some of the home's information, or both addresses.
    public static func allows(fields: [String: Any]) -> Bool {
        let names = fields.keys.map(SystemPagesCoreConfigField.init(rawValue:))
        guard !names.isEmpty, !names.contains(nil) else {
            return false
        }
        let addresses = names.compactMap { $0 }.filter(\.isAddress)
        return addresses.isEmpty || (addresses.count == names.count && names.count == 2)
    }
}
