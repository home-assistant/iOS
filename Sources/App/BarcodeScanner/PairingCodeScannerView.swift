import Shared
import SwiftUI

/// The app's QR code scanner, for the code an Apple TV or Apple Watch shows to be signed in.
///
/// It goes through the scanner's hosting controller, which keeps the camera the right way up.
struct PairingCodeScannerView: UIViewControllerRepresentable {
    let title: String
    let description: String
    /// Called with what each code says. The scanner stays up until it is dismissed.
    let onScanned: (String) -> Void
    /// Called with the camera before it starts. Replaceable so tests never raise the system prompt.
    let prepareCamera: (BarcodeScannerCamera) -> Void

    func makeUIViewController(context: Context) -> BarcodeScannerHostingController {
        let scanner = BarcodeScannerView(
            title: title,
            description: description,
            viewModel: BarcodeScannerViewModel(onScanned: { code, _ in onScanned(code) })
        )
        prepareCamera(scanner.cameraDataModel.camera)
        return BarcodeScannerHostingController(rootView: scanner)
    }

    func updateUIViewController(_ controller: BarcodeScannerHostingController, context: Context) {}
}

#Preview {
    PairingCodeScannerView(
        title: L10n.Settings.AppleTv.scan,
        description: L10n.Settings.AppleTv.scanDescription,
        onScanned: { _ in },
        prepareCamera: { _ in }
    )
}
