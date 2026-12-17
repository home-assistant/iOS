import Foundation

/// How a moment in time is written, the frontend's `TimestampRenderingFormat`
/// (`src/panels/lovelace/components/types.ts`): a type, and optionally a variant of it.
public struct TimestampRenderingFormat: Hashable, Sendable {
    public var type: TimestampRenderingType
    public var style: TimestampRenderingStyle?

    public init(type: TimestampRenderingType, style: TimestampRenderingStyle? = nil) {
        self.type = type
        self.style = style
    }

    /// How long ago or how far ahead, which is how the frontend writes a moment unless told
    /// otherwise.
    public static let relative = TimestampRenderingFormat(type: .relative)
}
