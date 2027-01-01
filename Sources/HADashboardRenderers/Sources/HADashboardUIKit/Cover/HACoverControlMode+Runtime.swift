extension HACoverControlMode {
    /// The control's mode for what of a cover the runtime speaks of.
    init(_ mode: CoverControlMode) {
        switch mode {
        case .position: self = .position
        case .tilt: self = .tilt
        }
    }

    /// What of a cover the control works, in the runtime's terms.
    var runtimeMode: CoverControlMode {
        switch self {
        case .position: .position
        case .tilt: .tilt
        }
    }
}
