import CoreGraphics

struct CameraZoomState: Equatable {
    static let doubleTapScale: CGFloat = 2
    static let dismissTranslation: CGFloat = 100

    private(set) var scale: CGFloat = 1
    private(set) var offset: CGSize = .zero
    private var lastScale: CGFloat = 1
    private var previousFrameScale: CGFloat = 1
    private var lastOffset: CGSize = .zero

    var isZoomed: Bool {
        scale > 1
    }

    mutating func pinchBegan() {
        previousFrameScale = lastScale
    }

    mutating func pinchChanged(factor: CGFloat, midpoint: CGPoint, in containerSize: CGSize) {
        let proposedScale = max(lastScale * factor, 1)
        let ratio = proposedScale / max(previousFrameScale, 1)
        let pX = midpoint.x - containerSize.width / 2
        let pY = midpoint.y - containerSize.height / 2
        let newOffset = CGSize(
            width: pX * (1 - ratio) + offset.width * ratio,
            height: pY * (1 - ratio) + offset.height * ratio
        )

        scale = proposedScale
        offset = clampedOffset(for: newOffset, in: containerSize)
        previousFrameScale = proposedScale
    }

    mutating func pinchEnded(in containerSize: CGSize) {
        lastScale = scale
        previousFrameScale = scale
        offset = clampedOffset(for: offset, in: containerSize)
        lastOffset = offset
    }

    mutating func doubleTap(at location: CGPoint, in containerSize: CGSize) {
        guard !isZoomed else {
            self = CameraZoomState()
            return
        }
        let target = Self.doubleTapScale
        let pX = location.x - containerSize.width / 2
        let pY = location.y - containerSize.height / 2
        scale = target
        lastScale = target
        previousFrameScale = target
        offset = clampedOffset(for: CGSize(width: pX * (1 - target), height: pY * (1 - target)), in: containerSize)
        lastOffset = offset
    }

    mutating func dragChanged(translation: CGSize, in containerSize: CGSize) {
        guard isZoomed else { return }
        let newOffset = CGSize(
            width: lastOffset.width + translation.width,
            height: lastOffset.height + translation.height
        )
        offset = clampedOffset(for: newOffset, in: containerSize)
    }

    mutating func dragEnded(in containerSize: CGSize) {
        guard isZoomed else { return }
        offset = clampedOffset(for: offset, in: containerSize)
        lastOffset = offset
    }

    func dismisses(onDragBy translation: CGSize) -> Bool {
        !isZoomed && translation.height > Self.dismissTranslation
    }

    private func clampedOffset(for offset: CGSize, in containerSize: CGSize) -> CGSize {
        guard isZoomed else { return .zero }
        let maxX = (containerSize.width * scale - containerSize.width) / 2
        let maxY = (containerSize.height * scale - containerSize.height) / 2
        return CGSize(
            width: min(max(offset.width, -maxX), maxX),
            height: min(max(offset.height, -maxY), maxY)
        )
    }
}
