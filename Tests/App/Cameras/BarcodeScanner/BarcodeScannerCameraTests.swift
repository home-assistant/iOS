import AVFoundation
import CoreImage
@testable import HomeAssistant
import Testing

/// The barcode scanner's camera: whether it starts depending on camera access, and how frames reach
/// the preview. The simulator has no camera, so a session that is allowed to start finds no input
/// and stays stopped, the same as on a device whose camera is unavailable.
struct BarcodeScannerCameraTests {
    private final class AccessRequests {
        var count = 0
    }

    /// Waits for everything the camera queued on its session queue so far.
    private func settle(_ camera: BarcodeScannerCamera) async {
        _ = await camera.currentVideoOrientation
    }

    @Test func readsCameraAccessFromTheSystemByDefault() {
        let camera = BarcodeScannerCamera()
        #expect(camera.authorizationStatus() == AVCaptureDevice.authorizationStatus(for: .video))
    }

    @Test(arguments: [AVAuthorizationStatus.denied, .restricted])
    func doesNotStartWithoutCameraAccess(status: AVAuthorizationStatus) async {
        let camera = BarcodeScannerCamera()
        let requests = AccessRequests()
        camera.authorizationStatus = { status }
        camera.requestAccess = {
            requests.count += 1
            return true
        }

        await camera.start()
        await settle(camera)

        #expect(!camera.isRunning)
        #expect(requests.count == 0)
    }

    @Test func asksForCameraAccessTheFirstTime() async {
        let camera = BarcodeScannerCamera()
        let requests = AccessRequests()
        camera.authorizationStatus = { .notDetermined }
        camera.requestAccess = {
            requests.count += 1
            return false
        }

        await camera.start()
        await settle(camera)

        #expect(requests.count == 1)
        #expect(!camera.isRunning)
    }

    @Test func aSessionWithoutACameraStaysStopped() async {
        let camera = BarcodeScannerCamera()
        let requests = AccessRequests()
        camera.authorizationStatus = { .notDetermined }
        camera.requestAccess = {
            requests.count += 1
            return true
        }

        await camera.start()
        await settle(camera)
        #expect(requests.count == 1)
        #expect(!camera.isRunning)

        camera.authorizationStatus = { .authorized }
        await camera.start()
        await settle(camera)
        #expect(!camera.isRunning)
    }

    @Test func framesReachThePreviewUntilItIsPaused() async throws {
        let camera = BarcodeScannerCamera()
        let stream = try #require(camera.previewStream)
        let output = AVCaptureVideoDataOutput()
        let connection = AVCaptureConnection(inputPorts: [], output: output)

        camera.isPreviewPaused = true
        try camera.captureOutput(
            output,
            didOutput: BarcodeScannerSampleBuffer.make(width: 4, height: 2),
            from: connection
        )
        camera.isPreviewPaused = false
        try camera.captureOutput(
            output,
            didOutput: BarcodeScannerSampleBuffer.make(width: 8, height: 6),
            from: connection
        )

        var iterator = stream.makeAsyncIterator()
        let frame = await iterator.next()
        // The paused frame was dropped; the first one through is the second.
        #expect(frame?.extent.size == CGSize(width: 8, height: 6))
    }

    @Test func anEmptyDetectionIsIgnored() {
        let camera = BarcodeScannerCamera()
        let delegate = RecordingBarcodeScannerDelegate()
        camera.delegate = delegate

        camera.metadataOutput(
            AVCaptureMetadataOutput(),
            didOutput: [],
            from: AVCaptureConnection(inputPorts: [], output: AVCaptureMetadataOutput())
        )

        #expect(delegate.detections.isEmpty)
    }
}
