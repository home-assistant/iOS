import Foundation
import HADevicePairing
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing

@Suite(.sharedState)
@MainActor
struct AppleTVSettingsTests {
    /// The Apple TV app is only on TestFlight while it matures.
    @Test(arguments: [true, false])
    func isListedOnTestFlightOnly(isTestFlight: Bool) {
        Current.isTestFlight = isTestFlight
        #expect(SettingsItem.appleTV.isVisible == isTestFlight)
        #expect(SettingsSection.appleEcosystem.items.contains(.appleTV) == isTestFlight)
    }

    @Test func isFoundBySearch() {
        #expect(SettingsItem.appleTV.matches(searchQuery: "tvos"))
        #expect(SettingsItem.appleTV.matches(searchQuery: L10n.Settings.AppleTv.scan))
    }

    @Test func theScreensRender() async throws {
        let settings = await SwiftUIScreenDriver.show(AppleTVSettingsView())
        #expect(settings.sectionCount > 1)
        settings.close()

        let offer = PairingOffer(
            deviceName: "Living Room",
            hosts: ["192.168.1.20"],
            port: 1,
            publicKey: Data(),
            sessionID: Data()
        )
        let signIn = await SwiftUIScreenDriver.show(AppleTVSignInView(offer: offer, servers: [ServerFixture.standard]))
        #expect(signIn.sectionCount > 1)
        signIn.close()
    }

    @Test func aScanTheAppAskedForComesBackToIt() {
        var scanned: [String] = []
        var aborted: [BarcodeScannerViewModel.AbortReason] = []
        let model = BarcodeScannerViewModel(
            onScanned: { code, _ in scanned.append(code) },
            onAborted: { aborted.append($0) }
        )
        model.didDetectBarcode("hello", format: "qr_code")
        model.aborted(.canceled)
        #expect(scanned == ["hello"])
        #expect(aborted == [.canceled])
    }
}
