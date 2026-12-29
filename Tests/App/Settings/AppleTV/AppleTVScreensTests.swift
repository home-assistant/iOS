import CryptoKit
import Foundation
import HADevicePairing
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing

/// Signing an Apple TV in as a person does it: from the button in Settings, through the scanner, to the
/// sheet that says how it went.
@Suite(.sharedState)
@MainActor
struct AppleTVScreensTests {
    private let offer = PairingOffer(
        deviceName: "Living Room",
        hosts: ["192.168.1.20"],
        port: 5000,
        publicKey: Curve25519.KeyAgreement.PrivateKey().publicKey.rawRepresentation,
        sessionID: Data(repeating: 2, count: 16)
    )

    /// Holds a login or a sending until the test has looked at the screen.
    private final class Gate {
        private(set) var isWaiting = false
        private var continuation: CheckedContinuation<Void, Never>?

        func wait() async {
            await withCheckedContinuation {
                continuation = $0
                isWaiting = true
            }
        }

        func open() {
            continuation?.resume()
            continuation = nil
        }
    }

    private func settings() async -> SwiftUIScreenDriver {
        await SwiftUIScreenDriver.show(AppleTVSettingsView { camera in
            camera.authorizationStatus = { .denied }
        })
    }

    private func scanner(on screen: SwiftUIScreenDriver) async -> BarcodeScannerHostingController? {
        func find(in controller: UIViewController?) -> BarcodeScannerHostingController? {
            guard let controller else { return nil }
            return controller as? BarcodeScannerHostingController
                ?? controller.children.lazy.compactMap { find(in: $0) }.first
        }
        var scanner: BarcodeScannerHostingController?
        await screen.waitUntil {
            scanner = find(in: screen.presented)
            return scanner?.rootView.cameraDataModel.delegate != nil
        }
        return scanner
    }

    /// An address can be entered instead.
    @Test func aCodeIsScannedWithoutAServerToo() async throws {
        Current.servers = FakeServerManager(initial: 0)
        let screen = await settings()
        defer { screen.close() }

        await screen.tapRow(IndexPath(item: 0, section: 1))

        let scanner = await scanner(on: screen)
        #expect(scanner != nil)
        #expect(screen.alert == nil)
    }

    @Test func anotherAddressCanBeEntered() async throws {
        var logins: [String] = []
        let model = AppleTVSignInModel(
            offer: offer,
            check: { _, _ in .found },
            waitForLogin: {
                logins.append($0.authDetails.request.serverURL.absoluteString)
                return "code"
            },
            send: { _, _ in .signedIn }
        )
        let screen = await SwiftUIScreenDriver.show(
            AppleTVSignInView(model: model, servers: [ServerFixture.withRemoteConnection]),
            inNavigationStack: false
        )
        defer { screen.close() }

        // Under the one server.
        await screen.tapRow(IndexPath(item: 1, section: 1))
        await screen.waitUntil { screen.presented != nil }
        #expect(screen.presented != nil)
        #expect(model.state == .ready)

        await screen.type("http://10.0.0.5:8123")
        await screen.pressReturn()
        await screen.waitUntil { model.state == .signedIn }
        #expect(model.state == .signedIn)
        #expect(logins == ["http://10.0.0.5:8123"])
    }

    @Test(arguments: [true, false])
    func theSheetAsksBeforeACertificateIsCopied(copies: Bool) async throws {
        var grants: [PairingGrant] = []
        let taking = PairingOffer(
            deviceName: offer.deviceName,
            hosts: offer.hosts,
            port: offer.port,
            publicKey: offer.publicKey,
            sessionID: offer.sessionID,
            takesCertificate: true
        )
        let server = Server.fake { info in
            info.connection.set(address: URL(string: "http://192.168.1.2:8123"), for: .internal)
            info.connection.set(address: URL(string: "https://external.example.com"), for: .external)
            info.connection.clientCertificate = ClientCertificate(keychainIdentifier: "id", displayName: "Mine")
        }
        let model = AppleTVSignInModel(offer: taking, material: { _ in
            ClientCertificateTransferItem(
                keychainIdentifier: "id",
                displayName: "Mine",
                p12Data: Data([1]),
                password: ""
            )
        }, check: { url, _ in
            url.scheme == "https" ? .clientCertificateRequired : .found
        }, waitForLogin: { _ in "code" }, send: { _, grant in
            grants.append(grant)
            return .signedIn
        })
        let screen = await SwiftUIScreenDriver.show(
            AppleTVSignInView(model: model, servers: [server]),
            inNavigationStack: false
        )
        defer { screen.close() }

        await screen.tapRow(IndexPath(item: 0, section: 1))
        await screen.waitUntil { screen.alert != nil }
        typealias Strings = L10n.Settings.AppleTv.Certificate
        #expect(screen.alert?.title == Strings.title)
        #expect(screen.alert?.message == Strings.message(server.info.name, "Living Room"))
        await screen.tapAlertButton(copies ? Strings.copy : Strings.doNotCopy)

        await screen.waitUntil { model.state == .signedIn }
        #expect(grants.count == 1)
        #expect((grants.first?.certificate != nil) == copies)
    }

    @Test func closingTheAddressWithoutOneChangesNothing() async throws {
        var checks = 0
        let model = AppleTVSignInModel(offer: offer, check: { _, _ in
            checks += 1
            return .found
        })
        let screen = await SwiftUIScreenDriver.show(
            AppleTVSignInView(model: model, servers: []),
            inNavigationStack: false
        )
        defer { screen.close() }

        await screen.tapRow(IndexPath(item: 0, section: 1))
        await screen.waitUntil { screen.presented != nil }
        await screen.dismissPresented()
        await screen.waitUntil { screen.presented == nil }
        await screen.settle()

        #expect(model.state == .ready)
        #expect(model.error == nil)
        #expect(checks == 0)
    }

    /// The Mac has it on a page, with the way back that its sheet would lack.
    @Test func anotherAddressIsEnteredOnAPageOnTheMac() async throws {
        let isCatalyst = Current.isCatalyst
        Current.isCatalyst = true
        defer { Current.isCatalyst = isCatalyst }
        let model = AppleTVSignInModel(
            offer: offer,
            check: { _, _ in .found },
            waitForLogin: { _ in "code" },
            send: { _, _ in .signedIn }
        )
        let screen = await SwiftUIScreenDriver.show(
            AppleTVSignInView(model: model, servers: []),
            inNavigationStack: false
        )
        defer { screen.close() }

        await screen.tapRow(IndexPath(item: 0, section: 1))
        let title = L10n.Onboarding.ManualUrlEntry.title
        var labels: [String] = []
        for _ in 0 ..< 200 where !labels.contains(title) {
            await screen.settle()
            labels = await screen.accessibilityLabels()
        }
        #expect(labels.contains(title))
        #expect(screen.presented == nil)

        await screen.type("http://10.0.0.5:8123")
        await screen.pressReturn()
        await screen.waitUntil { model.state == .signedIn }
        #expect(model.state == .signedIn)
    }

    @Test func theSheetIsKnownToBeGone() async {
        let model = AppleTVSignInModel(offer: offer)
        let screen = await SwiftUIScreenDriver.show(
            AppleTVSignInView(model: model, servers: []),
            inNavigationStack: false
        )
        #expect(model.isShown)
        screen.close()
        await screen.waitUntil { !model.isShown }
        #expect(!model.isShown)
    }

    @Test func theSheetSaysThatItIsLooking() async throws {
        let checking = Gate()
        let model = AppleTVSignInModel(offer: offer, check: { _, _ in
            await checking.wait()
            return .notFound
        }, waitForLogin: { _ in "code" }, send: { _, _ in .signedIn })
        let screen = await SwiftUIScreenDriver.show(
            AppleTVSignInView(model: model, servers: []),
            inNavigationStack: false
        )
        defer { screen.close() }

        let address = try #require(URL(string: "http://10.0.0.5:8123"))
        let signIn = Task { await model.signIn(toAddress: address) }
        await screen.waitUntil { checking.isWaiting }
        await screen.settle()
        let labels = await screen.accessibilityLabels()
        #expect(labels.contains(L10n.Settings.AppleTv.checking))
        checking.open()
        await signIn.value

        await screen.waitUntil { screen.alert != nil }
        #expect(
            screen.alert?.message == AppleTVSignInError.notFound(address: "http://10.0.0.5:8123")
                .localizedDescription
        )
    }

    @Test func aScannedCodeAsksWhichServerToSignInTo() async throws {
        Current.servers = FakeServerManager(initial: 1)
        let screen = await settings()
        defer { screen.close() }

        await screen.tapRow(IndexPath(item: 0, section: 1))
        let presented = await scanner(on: screen)
        let scanner = try #require(presented)
        let link = try #require(offer.url?.absoluteString)
        // The camera goes on reporting it until the scanner is gone.
        scanner.rootView.cameraDataModel.didDetectBarcode(link, format: "qr_code")
        await screen.settle(1)
        scanner.rootView.cameraDataModel.didDetectBarcode(link, format: "qr_code")

        let title = L10n.Settings.AppleTv.signIn("Living Room")
        var labels: [String] = []
        for _ in 0 ..< 200 where !labels.contains(title) {
            await screen.settle()
            labels = await screen.accessibilityLabels()
        }
        #expect(labels.contains(title))
    }

    @Test func aCodeThatIsNotAnAppleTVsIsSaid() async throws {
        Current.servers = FakeServerManager(initial: 1)
        let screen = await settings()
        defer { screen.close() }

        await screen.tapRow(IndexPath(item: 0, section: 1))
        let presented = await scanner(on: screen)
        let scanner = try #require(presented)
        scanner.rootView.cameraDataModel.didDetectBarcode("https://example.com", format: "qr_code")

        await screen.waitUntil { screen.alert != nil }
        #expect(screen.alert?.message == AppleTVSignInError.invalidCode.localizedDescription)
    }

    @Test func theSheetFollowsTheSignIn() async throws {
        let login = Gate()
        let sending = Gate()
        let model = AppleTVSignInModel(offer: offer, waitForLogin: { _ in
            await login.wait()
            return "code"
        }, send: { _, _ in
            await sending.wait()
            return .signedIn
        })
        let screen = await SwiftUIScreenDriver.show(
            AppleTVSignInView(model: model, servers: [ServerFixture.withRemoteConnection]),
            inNavigationStack: false
        )
        defer { screen.close() }

        await screen.tapRow(IndexPath(item: 0, section: 1))
        await screen.waitUntil { login.isWaiting && screen.presented != nil }
        #expect(model.state == .loggingIn)
        login.open()

        await screen.waitUntil { sending.isWaiting && screen.presented == nil }
        #expect(model.state == .sending)
        await screen.settle()
        let whileSending = await screen.accessibilityLabels()
        #expect(whileSending.contains(L10n.Settings.AppleTv.sending))
        sending.open()

        await screen.waitUntil { model.state == .signedIn }
        await screen.settle()
        let done = await screen.accessibilityLabels()
        #expect(done.contains(L10n.Settings.AppleTv.success("Living Room")))
    }

    @Test func theSheetSaysWhatWentWrong() async throws {
        let model = AppleTVSignInModel(
            offer: offer,
            waitForLogin: { _ in "code" },
            send: { _, _ in .refused }
        )
        let screen = await SwiftUIScreenDriver.show(
            AppleTVSignInView(model: model, servers: [ServerFixture.withRemoteConnection]),
            inNavigationStack: false
        )
        defer { screen.close() }

        await screen.tapRow(IndexPath(item: 0, section: 1))

        await screen.waitUntil { screen.alert != nil }
        #expect(screen.alert?.message == AppleTVSignInError.refused.localizedDescription)
        await screen.tapAlertButton(L10n.okLabel)
        await screen.waitUntil { model.error == nil }
        #expect(model.error == nil)
    }

    @Test func aScanNobodyWaitsForIsGivenUpQuietly() {
        var scanned: [String] = []
        let model = BarcodeScannerViewModel(onScanned: { code, _ in scanned.append(code) })
        model.aborted(.canceled)
        #expect(scanned.isEmpty)
    }
}
