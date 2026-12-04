#if os(iOS) && !targetEnvironment(macCatalyst)
import Foundation
import PromiseKit

/// Whether an Apple Watch is paired with the phone, and whether it can be reached right now.
final class AppleWatchSensor: SensorProvider {
    let request: SensorProviderRequest
    init(request: SensorProviderRequest) {
        self.request = request
    }

    func sensors() -> Promise<[WebhookSensor]> {
        let _: AppleWatchSensorUpdateSignaler = request.dependencies.updateSignaler(for: self)
        let status = Current.systemStatus
        let watchState = status.watchState()

        let isPaired: Bool
        let isAppInstalled: Bool
        switch watchState {
        case .notPaired:
            isPaired = false
            isAppInstalled = false
        case .paired(.notInstalled):
            isPaired = true
            isAppInstalled = false
        case .paired(.installed):
            isPaired = true
            isAppInstalled = true
        }

        return .value([with(WebhookSensor(
            name: "Apple Watch",
            uniqueID: WebhookSensorId.appleWatch.rawValue,
            icon: isPaired ? "mdi:watch" : "mdi:watch-off",
            state: isPaired
        )) {
            $0.Type = "binary_sensor"
            $0.Attributes = [
                "Watch App Installed": isAppInstalled,
                // Only an installed watch app can be reached.
                "Reachable": isAppInstalled && status.isWatchReachable(),
            ]
        }])
    }
}
#endif
