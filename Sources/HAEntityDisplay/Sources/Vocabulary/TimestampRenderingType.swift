import Foundation

/// The ways a moment in time can be written, the frontend's `TIMESTAMP_RENDERING_FORMATS`
/// (`src/panels/lovelace/components/types.ts`).
public enum TimestampRenderingType: String, CaseIterable, Hashable, Sendable {
    /// How long ago or how far ahead: "5 minutes ago", "in 2 hours".
    case relative
    /// How long it has been, without a direction: "5 minutes".
    case total
    case date
    case time
    case datetime
    /// A format name this package does not know, which the frontend writes as "Invalid display
    /// format".
    case unknown

    /// Maps a format name from a dashboard to a case, and anything unmapped to `unknown`.
    public init(configValue: String) {
        self = Self(rawValue: configValue) ?? .unknown
    }

    /// Whether the text changes as time passes, the frontend's `INTERVAL_FORMAT`. The frontend
    /// rewrites such a text every second.
    public var isInterval: Bool {
        self == .relative || self == .total
    }
}
