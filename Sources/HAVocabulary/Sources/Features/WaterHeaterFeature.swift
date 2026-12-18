/// What a water heater can do, as the bits of its `supported_features`: the frontend's
/// `WaterHeaterEntityFeature`.
public enum WaterHeaterFeature: Int, CaseIterable {
    case targetTemperature = 1
    case operationMode = 2
    case awayMode = 4
    case onOff = 8

    /// Whether a heater whose `supported_features` is `features` can do this.
    public func isSupported(by features: Int) -> Bool {
        features & rawValue != 0
    }
}
