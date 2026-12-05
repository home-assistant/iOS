#if os(iOS)
import Foundation
import PromiseKit
import UIKit

/// Whether the device is in light or dark mode.
///
/// iOS tells an app about a change of appearance only through its views, so the sensor is read along
/// with the others rather than signalling a change itself.
final class AppearanceSensor: SensorProvider {
    let request: SensorProviderRequest
    init(request: SensorProviderRequest) {
        self.request = request
    }

    func sensors() -> Promise<[WebhookSensor]> {
        DispatchQueue.main.async(.promise) {
            let style = Current.systemStatus.userInterfaceStyle()
            return [WebhookSensor(
                name: "Appearance",
                uniqueID: WebhookSensorId.appearance.rawValue,
                icon: style == .dark ? "mdi:weather-night" : "mdi:white-balance-sunny",
                state: style.map(Self.description(of:)) ?? "unavailable"
            )]
        }
    }

    static func description(of style: UIUserInterfaceStyle) -> String {
        switch style {
        case .light: return "light"
        case .dark: return "dark"
        case .unspecified: return "unspecified"
        @unknown default: return "unknown"
        }
    }
}
#endif
