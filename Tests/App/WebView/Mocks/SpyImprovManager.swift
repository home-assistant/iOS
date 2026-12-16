import Combine
import CoreBluetooth
import Improv_iOS

/// An Improv manager that never touches Bluetooth, counting the scans it was asked to start and stop.
final class SpyImprovManager: ImprovManagerProtocol {
    @Published var bluetoothState: CBManagerState = .poweredOff
    @Published var errorState: ErrorState?
    @Published var deviceState: DeviceState?
    @Published var lastResult: [String]?
    @Published var foundDevices: [String: CBPeripheral] = [:]
    @Published var scanInProgress = false
    @Published var connectedDevice: CBPeripheral?
    weak var delegate: ImprovManagerDelegate?

    private(set) var scans = 0
    private(set) var stops = 0

    func scan() { scans += 1 }
    func stopScan() { stops += 1 }
    func connectToDevice(_ peripheral: CBPeripheral) {}
    func disconnectFromDevice(_ peripheral: CBPeripheral) {}
    func identifyDevice() -> BluetoothManagerError? { nil }
    func sendWifi(ssid: String, password: String) -> BluetoothManagerError? { nil }
    func reset() {}
}
