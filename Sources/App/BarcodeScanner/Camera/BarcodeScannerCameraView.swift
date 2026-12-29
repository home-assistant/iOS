import SwiftUI

struct BarcodeScannerCameraView: View {
    @StateObject private var model: BarcodeScannerDataModel
    private let shouldStartCamera: Bool

    /// - Parameter scanArea: Where codes are looked for. Only the view that starts the camera says so.
    init(
        scanArea: BarcodeScannerScanArea? = nil,
        model: BarcodeScannerDataModel,
        shouldStartCamera: Bool = true
    ) {
        self._model = .init(wrappedValue: model)
        self.shouldStartCamera = shouldStartCamera

        if shouldStartCamera, let scanArea {
            model.camera.scanArea = scanArea
        }
    }

    var body: some View {
        GeometryReader { geometry in
            if let image = $model.viewfinderImage.wrappedValue {
                image
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
            }
        }
        .task {
            if shouldStartCamera {
                await model.camera.start()
            }
        }
        .onDisappear {
            model.stop()
        }
    }
}
