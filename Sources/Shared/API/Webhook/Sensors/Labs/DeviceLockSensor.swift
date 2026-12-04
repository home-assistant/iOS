#if os(iOS) && !targetEnvironment(macCatalyst)
import Foundation
import PromiseKit

/// Whether the device is locked, read from whether iOS has locked away the app's protected files.
///
/// iOS does that a few seconds after the screen locks, and only on a device with a passcode, so the
/// sensor follows the lock with that delay and always reads unlocked without a passcode.
final class DeviceLockSensor: SensorProvider {
    let request: SensorProviderRequest
    init(request: SensorProviderRequest) {
        self.request = request
    }

    func sensors() -> Promise<[WebhookSensor]> {
        let _: DeviceLockSensorUpdateSignaler = request.dependencies.updateSignaler(for: self)
        return DispatchQueue.main.async(.promise) {
            let isProtectedDataAvailable = Current.systemStatus.isProtectedDataAvailable()
            return [with(WebhookSensor(
                name: "Device Locked",
                uniqueID: WebhookSensorId.deviceLocked.rawValue,
                icon: isProtectedDataAvailable == false ? "mdi:cellphone-lock" : "mdi:cellphone",
                state: isProtectedDataAvailable.map { !$0 } ?? "unavailable"
            )) {
                $0.Type = "binary_sensor"
            }]
        }
    }
}
#endif
