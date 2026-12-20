import HADashboardUIKit
import Shared

/// What a direction of the wind is called in the user's language.
enum DashboardWindDirectionText {
    static func text(for direction: CardinalDirection) -> String {
        switch direction {
        case .n: L10n.NativeHome.Weather.CardinalDirection.n
        case .nne: L10n.NativeHome.Weather.CardinalDirection.nne
        case .ne: L10n.NativeHome.Weather.CardinalDirection.ne
        case .ene: L10n.NativeHome.Weather.CardinalDirection.ene
        case .e: L10n.NativeHome.Weather.CardinalDirection.e
        case .ese: L10n.NativeHome.Weather.CardinalDirection.ese
        case .se: L10n.NativeHome.Weather.CardinalDirection.se
        case .sse: L10n.NativeHome.Weather.CardinalDirection.sse
        case .s: L10n.NativeHome.Weather.CardinalDirection.s
        case .ssw: L10n.NativeHome.Weather.CardinalDirection.ssw
        case .sw: L10n.NativeHome.Weather.CardinalDirection.sw
        case .wsw: L10n.NativeHome.Weather.CardinalDirection.wsw
        case .w: L10n.NativeHome.Weather.CardinalDirection.w
        case .wnw: L10n.NativeHome.Weather.CardinalDirection.wnw
        case .nw: L10n.NativeHome.Weather.CardinalDirection.nw
        case .nnw: L10n.NativeHome.Weather.CardinalDirection.nnw
        }
    }
}
