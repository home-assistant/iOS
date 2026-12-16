import Foundation

/// The group a `home-summary` card is about: the frontend's `HomeSummary`.
public enum HomeSummary: String, Equatable, Sendable {
    case alerts
    case light
    case climate
    case security
    case mediaPlayers = "media_players"
    case maintenance
    case energy
    case persons
    case unknown

    /// In the frontend's order, which is the order an area view lists its groups in.
    public static let all: [HomeSummary] = [
        .alerts, .light, .climate, .security, .mediaPlayers, .maintenance, .energy, .persons,
    ]
}
