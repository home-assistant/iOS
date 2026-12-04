#if os(iOS) && !targetEnvironment(macCatalyst)
import Foundation
import PromiseKit
import UIKit

/// Whether the app's screen is in portrait or landscape. Only known while the app is on screen.
final class ScreenOrientationSensor: SensorProvider {
    let request: SensorProviderRequest
    init(request: SensorProviderRequest) {
        self.request = request
    }

    func sensors() -> Promise<[WebhookSensor]> {
        let _: ScreenOrientationSensorUpdateSignaler = request.dependencies.updateSignaler(for: self)
        return DispatchQueue.main.async(.promise) {
            let orientation = Current.systemStatus.interfaceOrientation()
            return [WebhookSensor(
                name: "Screen Orientation",
                uniqueID: WebhookSensorId.screenOrientation.rawValue,
                icon: orientation?.isLandscape == true ? "mdi:phone-rotate-landscape" : "mdi:phone-rotate-portrait",
                state: orientation.map(Self.description(of:)) ?? "unavailable"
            )]
        }
    }

    static func description(of orientation: UIInterfaceOrientation) -> String {
        switch orientation {
        case .portrait: return "portrait"
        case .portraitUpsideDown: return "portrait_upside_down"
        case .landscapeLeft: return "landscape_left"
        case .landscapeRight: return "landscape_right"
        case .unknown: return "unknown"
        @unknown default: return "unknown"
        }
    }
}
#endif
