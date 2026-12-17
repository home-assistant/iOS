/// Where a cover was asked to go and has not reached yet: the frontend's `CoverRequest`.
struct CoverRequest: Equatable {
    let mode: HACoverControlMode
    let value: Double
}
