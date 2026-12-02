import AVFoundation

protocol VideoOrientationConnection: AnyObject {
    var isVideoOrientationSupported: Bool { get }
    var videoOrientation: AVCaptureVideoOrientation { get set }
}

extension AVCaptureConnection: VideoOrientationConnection {}

extension VideoOrientationConnection {
    func setVideoOrientationIfSupported(_ orientation: AVCaptureVideoOrientation) {
        guard isVideoOrientationSupported else { return }
        videoOrientation = orientation
    }
}
