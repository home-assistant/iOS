import Foundation

/// The tabs of the profile (`ha-panel-profile`), by the last part of their address:
/// `/profile/general` and `/profile/security`.
public enum ProfileTab: String, CaseIterable, Hashable, Sendable {
    case general
    case security

    /// The tab an address opens, `general` for `/profile` and anything it does not name.
    public init(address: String?) {
        let page = address?.split(whereSeparator: { $0 == "?" || $0 == "#" }).first ?? ""
        let components = page.split(separator: "/").map(String.init)
        self = components.dropFirst().first.flatMap(Self.init(rawValue:)) ?? .general
    }

    /// The tab's address on the server.
    public var address: String {
        "/" + Self.panel + "/" + rawValue
    }

    /// The panel the profile is served under.
    public static let panel = "profile"
}
