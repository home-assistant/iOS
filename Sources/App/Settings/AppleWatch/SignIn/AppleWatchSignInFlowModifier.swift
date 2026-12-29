import HADevicePairing
import Shared
import SwiftUI

/// Scans the code of an Apple Watch and signs the watch in, from the button this is attached to.
struct AppleWatchSignInFlowModifier: ViewModifier {
    @Binding var isScanning: Bool
    /// The server to sign in to, also when the watch is already. `nil` leaves it to the person.
    let server: Server?
    /// Called when the sign-in was closed, whether or not it was used.
    let onDone: (() -> Void)?
    /// See ``PairingCodeScannerView/prepareCamera``.
    let prepareCamera: ((BarcodeScannerCamera) -> Void)?

    /// What was scanned, held until the scanner is gone: two presentations cannot cross.
    @State private var scanned: WatchPairingOffer?
    @State private var offer: WatchPairingOffer?
    @State private var error: AppleWatchSignInError?

    func body(content: Content) -> some View {
        content
            .fullScreenCover(isPresented: $isScanning, onDismiss: {
                offer = scanned
                scanned = nil
            }) {
                PairingCodeScannerView(
                    title: L10n.Settings.AppleWatch.SignIn.scan,
                    description: L10n.Settings.AppleWatch.SignIn.scanDescription,
                    onScanned: handle,
                    prepareCamera: { prepareCamera?($0) }
                )
                .ignoresSafeArea()
            }
            .sheet(item: $offer, onDismiss: onDone) { offer in
                AppleWatchSignInView(offer: offer, renewing: server)
            }
            .alert(
                L10n.Settings.AppleWatch.SignIn.Error.title,
                isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } }),
                presenting: error
            ) { _ in
                Button(L10n.okLabel, role: .cancel) {}
            } message: { error in
                Text(error.localizedDescription)
            }
    }

    private func handle(_ code: String) {
        // The camera reports a code for as long as it sees it.
        guard isScanning, scanned == nil else {
            return
        }
        do {
            scanned = try WatchPairingOffer(link: code)
        } catch {
            self.error = error as? AppleWatchSignInError
        }
        isScanning = false
    }
}

extension View {
    func appleWatchSignInFlow(
        isScanning: Binding<Bool>,
        server: Server? = nil,
        prepareCamera: ((BarcodeScannerCamera) -> Void)? = nil,
        onDone: (() -> Void)? = nil
    ) -> some View {
        modifier(AppleWatchSignInFlowModifier(
            isScanning: isScanning,
            server: server,
            onDone: onDone,
            prepareCamera: prepareCamera
        ))
    }
}
