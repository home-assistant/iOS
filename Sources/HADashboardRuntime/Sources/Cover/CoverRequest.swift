/// Where a cover was asked to go and has not reached yet: the frontend's `CoverRequest`.
public struct CoverRequest: Equatable {
    public let mode: CoverControlMode
    public let value: Double

    public init(mode: CoverControlMode, value: Double) {
        self.mode = mode
        self.value = value
    }
}
