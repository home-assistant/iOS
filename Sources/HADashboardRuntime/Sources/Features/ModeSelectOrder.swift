/// How a mode-select feature puts the entity's modes in order.
enum ModeSelectOrder: Sendable {
    /// As the server lists them.
    case server
    /// A thermostat's: off first, then fan only, dry, cool, heat, heat/cool and auto, as the
    /// frontend's `compareClimateHvacModes` reversed.
    case hvac
    /// A water heater's: off first, then the frontend's `OPERATION_MODES` from the last.
    case waterHeater

    /// The thermostat modes from last to first, as the frontend's `HVAC_MODES` reversed.
    private static let hvacModes: [ClimateHvacMode] = [.off, .fanOnly, .dry, .cool, .heat, .heatCool, .auto]

    func sorted(_ modes: [String]) -> [String] {
        switch self {
        case .server:
            return modes
        case .hvac:
            let order = Self.hvacModes.map(\.rawValue)
            return modes.enumerated().sorted { first, second in
                let firstOrder = order.firstIndex(of: first.element) ?? order.count
                let secondOrder = order.firstIndex(of: second.element) ?? order.count
                return (firstOrder, first.offset) < (secondOrder, second.offset)
            }.map(\.element)
        case .waterHeater:
            return WaterHeaterOperationMode.sorted(modes).reversed()
        }
    }
}
