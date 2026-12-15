import AVFoundation
@testable import HomeAssistant
import Testing

/// The model behind the scanner's camera views: turns camera frames into the viewfinder image and
/// passes detected barcodes on.
@MainActor
struct BarcodeScannerDataModelTests {
    @Test func cameraFramesBecomeTheViewfinderImage() async throws {
        let model = BarcodeScannerDataModel()
        defer { model.stop() }
        #expect(model.viewfinderImage == nil)

        let output = AVCaptureVideoDataOutput()
        let connection = AVCaptureConnection(inputPorts: [], output: output)
        let deadline = Date().addingTimeInterval(30)
        // The model starts listening on a task of its own; frames sent before that are not buffered
        // by the camera, so keep sending until one lands.
        while model.viewfinderImage == nil, Date() < deadline {
            try model.camera.captureOutput(
                output,
                didOutput: BarcodeScannerSampleBuffer.make(width: 8, height: 8),
                from: connection
            )
            try await Task.sleep(nanoseconds: 20_000_000)
        }
        #expect(model.viewfinderImage != nil)
    }

    @Test func detectedBarcodesArePassedOn() {
        let model = BarcodeScannerDataModel()
        defer { model.stop() }
        let delegate = RecordingBarcodeScannerDelegate()
        model.delegate = delegate

        model.camera.delegate?.didDetectBarcode("4006381333931", format: "ean13")

        #expect(delegate.detections.map(\.code) == ["4006381333931"])
        #expect(delegate.detections.map(\.format) == ["ean13"])
    }
}
