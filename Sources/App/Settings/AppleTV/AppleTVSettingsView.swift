import HADevicePairing
import Shared
import SwiftUI

/// Where an Apple TV is signed in from: what it is for, and the scanner for the code on its screen.
struct AppleTVSettingsView: View {
    /// See ``PairingCodeScannerView/prepareCamera``.
    private let prepareCamera: (BarcodeScannerCamera) -> Void

    @State private var isScanning = false
    /// What was scanned, held until the scanner is gone: two presentations cannot cross.
    @State private var scanned: PairingOffer?
    @State private var offer: PairingOffer?
    @State private var error: AppleTVSignInError?

    init(prepareCamera: @escaping (BarcodeScannerCamera) -> Void = { _ in }) {
        self.prepareCamera = prepareCamera
    }

    var body: some View {
        List {
            AppleLikeListTopRowHeader(
                image: .televisionIcon,
                title: L10n.Settings.AppleTv.title,
                subtitle: L10n.Settings.AppleTv.description
            )
            Section {
                Button(L10n.Settings.AppleTv.scan) {
                    isScanning = true
                }
            }
        }
        .fullScreenCover(isPresented: $isScanning, onDismiss: {
            offer = scanned
            scanned = nil
        }) {
            PairingCodeScannerView(
                title: L10n.Settings.AppleTv.scan,
                description: L10n.Settings.AppleTv.scanDescription,
                onScanned: handle,
                prepareCamera: prepareCamera
            )
            .ignoresSafeArea()
        }
        .sheet(item: $offer) { offer in
            AppleTVSignInView(offer: offer)
        }
        .alert(
            L10n.Settings.AppleTv.Error.title,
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
            scanned = try PairingOffer(link: code)
        } catch {
            self.error = error as? AppleTVSignInError
        }
        isScanning = false
    }
}

extension AppleTVSettingsView: SettingsScreenSearchable {
    static var settingsSearchEntries: [SettingsSearchEntry] {
        [SettingsSearchEntry(L10n.Settings.AppleTv.scan)]
    }
}

#Preview {
    NavigationStack {
        AppleTVSettingsView()
    }
}
