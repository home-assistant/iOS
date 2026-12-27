import Shared

/// What a direction of the wind is called in the user's language.
enum DashboardWindDirectionText {
    static func text(for direction: CardinalDirection) -> String {
        switch direction {
        case .n: FrontendStrings.uiCardWeatherCardinalDirectionN
        case .nne: FrontendStrings.uiCardWeatherCardinalDirectionNne
        case .ne: FrontendStrings.uiCardWeatherCardinalDirectionNe
        case .ene: FrontendStrings.uiCardWeatherCardinalDirectionEne
        case .e: FrontendStrings.uiCardWeatherCardinalDirectionE
        case .ese: FrontendStrings.uiCardWeatherCardinalDirectionEse
        case .se: FrontendStrings.uiCardWeatherCardinalDirectionSe
        case .sse: FrontendStrings.uiCardWeatherCardinalDirectionSse
        case .s: FrontendStrings.uiCardWeatherCardinalDirectionS
        case .ssw: FrontendStrings.uiCardWeatherCardinalDirectionSsw
        case .sw: FrontendStrings.uiCardWeatherCardinalDirectionSw
        case .wsw: FrontendStrings.uiCardWeatherCardinalDirectionWsw
        case .w: FrontendStrings.uiCardWeatherCardinalDirectionW
        case .wnw: FrontendStrings.uiCardWeatherCardinalDirectionWnw
        case .nw: FrontendStrings.uiCardWeatherCardinalDirectionNw
        case .nnw: FrontendStrings.uiCardWeatherCardinalDirectionNnw
        }
    }
}
