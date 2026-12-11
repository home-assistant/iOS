@testable import HomeAssistant

/// Records the barcodes reported to it.
final class RecordingBarcodeScannerDelegate: BarcodeScannerCameraDelegate, BarcodeScannerDataModelDelegate {
    private(set) var detections: [(code: String, format: String)] = []

    func didDetectBarcode(_ code: String, format: String) {
        detections.append((code, format))
    }
}
