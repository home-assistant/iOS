import CoreGraphics

/// The areas the system reserves over a view, such as the camera, in its coordinates.
struct ReservedRegions: Equatable {
    var frames: [CGRect] = []
    var size: CGSize = .zero
}
