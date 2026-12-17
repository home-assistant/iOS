/// The ways a water heater can run, in the order the frontend lists them: `OPERATION_MODES`.
public enum WaterHeaterOperationMode: String, CaseIterable {
    case electric
    case gas
    case heatPump = "heat_pump"
    case eco
    case performance
    case highDemand = "high_demand"
    case off

    /// A heater's modes in the frontend's order. A mode the app does not know goes last, in the
    /// order the heater listed it.
    public static func sorted(_ modes: [String]) -> [String] {
        let order = Dictionary(uniqueKeysWithValues: allCases.enumerated().map { ($0.element.rawValue, $0.offset) })
        return modes.enumerated().sorted { first, second in
            let firstOrder = order[first.element] ?? allCases.count
            let secondOrder = order[second.element] ?? allCases.count
            return (firstOrder, first.offset) < (secondOrder, second.offset)
        }.map(\.element)
    }
}
