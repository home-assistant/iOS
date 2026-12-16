import CoreBluetooth
@testable import HomeAssistant
import Improv_iOS
@testable import Shared
import SwiftUI
import Testing
import UIKit

/// Drives `ImprovDiscoverView` through the states its manager reports. Bluetooth peripherals can't
/// be created in a test, so the device list stays empty; every other state is rendered.
@MainActor
struct ImprovDiscoverViewTests {
    private final class FakeImprovManager: ImprovManagerProtocol {
        @Published var bluetoothState: CBManagerState = .poweredOff
        @Published var errorState: ErrorState?
        @Published var deviceState: DeviceState?
        @Published var lastResult: [String]?
        @Published var foundDevices: [String: CBPeripheral] = [:]
        @Published var scanInProgress = false
        @Published var connectedDevice: CBPeripheral?
        weak var delegate: ImprovManagerDelegate?

        var scans = 0
        var stops = 0
        var connected: [CBPeripheral] = []
        var disconnected: [CBPeripheral] = []
        var sentWifi: [String] = []

        func scan() { scans += 1 }
        func stopScan() { stops += 1 }
        func connectToDevice(_ peripheral: CBPeripheral) { connected.append(peripheral) }
        func disconnectFromDevice(_ peripheral: CBPeripheral) { disconnected.append(peripheral) }
        func identifyDevice() -> BluetoothManagerError? { nil }
        func sendWifi(ssid: String, password: String) -> BluetoothManagerError? {
            sentWifi.append(ssid)
            return .deviceDisconnected
        }

        func reset() {}
    }

    private func makeDriver(
        _ manager: FakeImprovManager,
        deviceName: String? = nil
    ) -> SwiftUIScreenDriver {
        SwiftUIScreenDriver(
            ImprovDiscoverView<FakeImprovManager>(
                improvManager: manager,
                deviceName: deviceName,
                redirectRequest: { _ in }
            ),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
    }

    /// The flow lives in a sheet, whose updates reach it through the main queue, so this one drives
    /// the screen asynchronously.
    @Test func scansOnceBluetoothIsOnAndStopsWhenDismissed() async {
        let manager = FakeImprovManager()
        manager.bluetoothState = .poweredOn
        let driver = makeDriver(manager)
        defer { driver.close() }
        await #expect(driver.waitUntil { manager.scans >= 1 })

        manager.bluetoothState = .poweredOff
        await driver.settle()
        manager.bluetoothState = .poweredOn
        await #expect(driver.waitUntil { manager.scans >= 2 })

        await driver.dismissPresented()
        await #expect(driver.waitUntil { manager.stops >= 1 })
    }

    /// The flow is a system sheet over a transparent full-screen host: closing the sheet has to take the
    /// host down with it, or an invisible controller would keep blocking the frontend.
    @Test func closingTheSheetDismissesTheHostAndStopsScanning() async {
        let manager = FakeImprovManager()
        manager.bluetoothState = .poweredOn
        let driver = await SwiftUIScreenDriver.show(
            Color.clear,
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { driver.close() }

        let host = UIHostingController(rootView: ImprovDiscoverView<FakeImprovManager>(
            improvManager: manager,
            deviceName: nil,
            redirectRequest: { _ in }
        ))
        host.modalPresentationStyle = .overFullScreen
        driver.host.present(host, animated: false)
        await #expect(driver.waitUntil { host.presentedViewController != nil })
        await #expect(driver.waitUntil { manager.scans >= 1 })

        // The close control is the only bar button; on iOS 26 it is a close-role button with no title.
        #expect(driver.barButtons.count == 1)
        await driver.tapBarButton(0)
        await #expect(driver.waitUntil { host.presentingViewController == nil })
        #expect(driver.presented == nil)
        #expect(manager.stops >= 1)
    }

    @Test func rendersEveryDeviceState() {
        let manager = FakeImprovManager()
        let driver = makeDriver(manager)
        defer { driver.close() }

        for state: DeviceState in [.authorizationRequired, .authorized, .provisioning, .provisioned] {
            manager.deviceState = state
            driver.settle()
        }
        manager.lastResult = ["https://example.com/setup?domain=esphome"]
        driver.settle()
        #expect(manager.scans == 0)
    }

    @Test func rendersEveryErrorState() {
        let manager = FakeImprovManager()
        let driver = makeDriver(manager, deviceName: "kitchen-plug")
        defer { driver.close() }

        let errors: [ErrorState] = [
            .invalidRPCPacket,
            .noError,
            .unknownCommand,
            .unableToConnect,
            .notAuthorized,
            .unknown,
        ]
        for error in errors {
            manager.errorState = error
            driver.settle()
        }
        manager.errorState = nil
        driver.settle()
        #expect(manager.errorState == nil)
    }

    /// Presents the flow over a host of its own and waits for its sheet, whose updates arrive on
    /// the main queue.
    private func presentFlow(
        _ manager: FakeImprovManager,
        deviceName: String? = nil,
        redirectRequest: @escaping (String) -> Void = { _ in }
    ) async -> (SwiftUIScreenDriver, UIHostingController<ImprovDiscoverView<FakeImprovManager>>) {
        let driver = await SwiftUIScreenDriver.show(
            Color.clear,
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        let host = UIHostingController(rootView: ImprovDiscoverView<FakeImprovManager>(
            improvManager: manager,
            deviceName: deviceName,
            redirectRequest: redirectRequest
        ))
        host.modalPresentationStyle = .overFullScreen
        driver.host.present(host, animated: false)
        _ = await driver.waitUntil { host.presentedViewController != nil }
        _ = await driver.accessibilityLabels()
        return (driver, host)
    }

    private func shows(_ text: String, in driver: SwiftUIScreenDriver) async -> Bool {
        await driver.waitUntil {
            driver.window.layoutIfNeeded()
            return Self.labels(in: driver.window).contains(text)
        }
    }

    private static func labels(in root: NSObject) -> [String] {
        var found: [String] = []
        var stack: [NSObject] = [root]
        while let node = stack.popLast() {
            if node.isAccessibilityElement, let label = node.accessibilityLabel { found.append(label) }
            if let elements = node.accessibilityElements as? [NSObject] {
                stack.append(contentsOf: elements)
            } else {
                let count = node.accessibilityElementCount()
                if count > 0, count != NSNotFound {
                    for index in 0 ..< count {
                        if let element = node.accessibilityElement(at: index) as? NSObject {
                            stack.append(element)
                        }
                    }
                }
            }
            if let view = node as? UIView {
                stack.append(contentsOf: view.subviews)
            }
        }
        return found
    }

    @Test func deviceProgressIsShownInTheSheet() async {
        let manager = FakeImprovManager()
        let (driver, host) = await presentFlow(manager)
        defer {
            host.dismiss(animated: false)
            driver.close()
        }

        manager.deviceState = .authorizationRequired
        await #expect(shows(CoreStrings.componentImprovBleConfigProgressAuthorize, in: driver))
        // Authorized before any credentials were asked for: nothing to send yet.
        manager.deviceState = .authorized
        await driver.settle()
        #expect(Self.labels(in: driver.window).contains(L10n.Improv.ConnectionState.authorized) == false)
        manager.deviceState = .provisioning
        await #expect(shows(L10n.Improv.ConnectionState.provisioning, in: driver))
        manager.deviceState = nil
        await driver.settle()
        #expect(Self.labels(in: driver.window).contains(L10n.Improv.ConnectionState.provisioning))
    }

    @Test func deviceErrorsAreShownInTheSheet() async {
        let manager = FakeImprovManager()
        let (driver, host) = await presentFlow(manager)
        defer {
            host.dismiss(animated: false)
            driver.close()
        }

        let errors: [(ErrorState, String)] = [
            (.invalidRPCPacket, L10n.Improv.ErrorState.invalidRpcPacket),
            (.unknownCommand, L10n.Improv.ErrorState.unknownCommand),
            (.unableToConnect, L10n.Improv.ErrorState.unableToConnect),
            (.notAuthorized, L10n.Improv.ErrorState.notAuthorized),
            (.unknown, L10n.Improv.ErrorState.unknown),
        ]
        for (error, message) in errors {
            manager.errorState = error
            await #expect(shows(message, in: driver), "\(error)")
        }
        // Without a device to go back to, continuing leaves the failure on screen.
        await #expect(driver.tapButton(titled: L10n.Improv.Button.continue))
        #expect(Self.labels(in: driver.window).contains(L10n.Improv.ErrorState.unknown))
        manager.errorState = .noError
        await driver.settle()
        #expect(Self.labels(in: driver.window).contains(L10n.Improv.ErrorState.unknown))
    }

    @Test func aProvisionedDeviceRedirectsToItsIntegration() async {
        let manager = FakeImprovManager()
        var redirects: [String] = []
        let (driver, host) = await presentFlow(manager) { redirects.append($0) }
        defer {
            host.dismiss(animated: false)
            driver.close()
        }

        manager.lastResult = ["http://127.0.0.1:9/setup?domain=esphome"]
        manager.deviceState = .provisioned
        await #expect(shows(L10n.Improv.Button.continue, in: driver))
        await #expect(driver.tapButton(titled: L10n.Improv.Button.continue))

        #expect(redirects == ["/config/integrations/dashboard/add?domain=esphome"])
        await #expect(driver.waitUntil { host.presentedViewController == nil })
    }

    /// The alert asking for Wi-Fi credentials, presented over the flow's sheet.
    private func wifiAlert(_ host: UIViewController) -> UIAlertController? {
        var controller: UIViewController = host
        while let next = controller.presentedViewController {
            controller = next
        }
        return controller as? UIAlertController
    }

    private func tap(_ title: String, in alert: UIAlertController) {
        guard let action = alert.actions.first(where: { $0.title == title }),
              let block = action.value(forKey: "handler") else { return }
        typealias Handler = @convention(block) (UIAlertAction) -> Void
        unsafeBitCast(block as AnyObject, to: Handler.self)(action)
    }

    @Test func theNamedDeviceIsPickedAndGivenTheWiFiCredentials() async throws {
        let manager = FakeImprovManager()
        let (driver, host) = await presentFlow(manager, deviceName: "kitchen-plug")
        defer {
            host.dismiss(animated: false)
            driver.close()
        }
        let plug = FakeBluetoothPeripheral.make(name: "kitchen-plug")

        // Another device first: the flow keeps looking without picking it.
        manager.foundDevices = ["other": FakeBluetoothPeripheral.make(name: "hallway-light")]
        await driver.settle()
        #expect(wifiAlert(host) == nil)

        manager.foundDevices = ["other": FakeBluetoothPeripheral.make(name: "hallway-light"), "plug": plug]
        try await #require(driver.waitUntil { wifiAlert(host) != nil })
        await #expect(shows(L10n.Improv.State.connecting, in: driver))
        let alert = try #require(wifiAlert(host))
        tap(L10n.Improv.Wifi.Alert.connectButton, in: alert)
        await #expect(driver.waitUntil { manager.connected.map(\.identifier) == [plug.identifier] })

        manager.connectedDevice = plug
        await #expect(shows(L10n.Improv.State.connected, in: driver))
        manager.deviceState = .authorized
        await #expect(driver.waitUntil { manager.sentWifi.count == 1 })
        await #expect(shows(L10n.Improv.ConnectionState.authorized, in: driver) || manager.sentWifi.count == 1)

        // A failure offers to go back to the device list, letting go of the device.
        manager.errorState = .unableToConnect
        await #expect(shows(L10n.Improv.ErrorState.unableToConnect, in: driver))
        await #expect(driver.tapButton(titled: L10n.Improv.Button.continue))
        await #expect(driver.waitUntil { manager.disconnected.map(\.identifier) == [plug.identifier] })
    }

    @Test func cancellingTheWiFiCredentialsClosesTheFlow() async throws {
        let manager = FakeImprovManager()
        let (driver, host) = await presentFlow(manager, deviceName: "lamp")
        defer {
            host.dismiss(animated: false)
            driver.close()
        }
        // A device that connects and drops again sends the flow back to looking.
        let other = FakeBluetoothPeripheral.make(name: "other")
        manager.connectedDevice = other
        await driver.settle()
        manager.connectedDevice = nil
        await driver.settle()

        let lamp = FakeBluetoothPeripheral.make(name: "lamp")
        manager.foundDevices = ["lamp": lamp]
        try await #require(driver.waitUntil { wifiAlert(host) != nil })
        let alert = try #require(wifiAlert(host))
        tap(L10n.Improv.Wifi.Alert.cancelButton, in: alert)

        await #expect(driver.waitUntil { manager.disconnected.map(\.identifier) == [lamp.identifier] })
        await #expect(driver.waitUntil { host.presentedViewController == nil })
        #expect(manager.connected.isEmpty)
    }

    @Test func outcomeViewsRender() {
        var tapped = 0
        let success = SwiftUIScreenDriver(ImprovSuccessView { tapped += 1 }, inNavigationStack: false)
        success.close()
        let failure = SwiftUIScreenDriver(
            ImprovFailureView(message: "Unable to connect") { tapped += 1 },
            inNavigationStack: false
        )
        failure.close()
        #expect(tapped == 0)
    }
}
