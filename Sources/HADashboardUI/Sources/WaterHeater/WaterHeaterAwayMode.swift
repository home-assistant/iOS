/// Whether a water heater is set for nobody being home: the values of its `away_mode` attribute.
enum WaterHeaterAwayMode: String, CaseIterable {
    case on
    case off

    var icon: MaterialDesignIcons {
        switch self {
        case .on: .accountArrowRightIcon
        case .off: .accountIcon
        }
    }
}
