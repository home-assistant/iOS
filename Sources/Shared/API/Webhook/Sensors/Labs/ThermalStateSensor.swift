#if os(iOS)
import Foundation
import PromiseKit

/// How hot the device is running, as iOS rates it before throttling.
final class ThermalStateSensor: SensorProvider {
    let request: SensorProviderRequest
    init(request: SensorProviderRequest) {
        self.request = request
    }

    func sensors() -> Promise<[WebhookSensor]> {
        let _: ThermalStateSensorUpdateSignaler = request.dependencies.updateSignaler(for: self)
        let state = Current.systemStatus.thermalState()
        return .value([WebhookSensor(
            name: "Thermal State",
            uniqueID: WebhookSensorId.thermalState.rawValue,
            icon: state.rawValue >= ProcessInfo.ThermalState.serious.rawValue
                ? "mdi:thermometer-alert"
                : "mdi:thermometer",
            state: Self.description(of: state)
        )])
    }

    static func description(of state: ProcessInfo.ThermalState) -> String {
        switch state {
        case .nominal: return "nominal"
        case .fair: return "fair"
        case .serious: return "serious"
        case .critical: return "critical"
        @unknown default: return "unknown"
        }
    }
}
#endif
