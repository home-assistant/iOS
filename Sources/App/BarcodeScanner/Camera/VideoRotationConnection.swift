import AVFoundation

@available(iOS 17, *)
protocol VideoRotationConnection: AnyObject {
    var videoRotationAngle: CGFloat { get set }
    func isVideoRotationAngleSupported(_ videoRotationAngle: CGFloat) -> Bool
}

@available(iOS 17, *)
extension AVCaptureConnection: VideoRotationConnection {}

@available(iOS 17, *)
extension VideoRotationConnection {
    /// Setting an angle the connection does not support raises an exception.
    func setVideoRotationAngleIfSupported(_ angle: CGFloat) {
        guard isVideoRotationAngleSupported(angle) else { return }
        videoRotationAngle = angle
    }
}
