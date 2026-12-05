#if os(iOS) && !targetEnvironment(macCatalyst)
import Foundation
import PromiseKit

/// Whether a call is ringing, being dialled, under way or on hold. Covers phone calls and calls in
/// apps that report them to iOS, such as FaceTime and WhatsApp.
final class PhoneCallSensor: SensorProvider {
    let request: SensorProviderRequest
    init(request: SensorProviderRequest) {
        self.request = request
    }

    func sensors() -> Promise<[WebhookSensor]> {
        let _: PhoneCallSensorUpdateSignaler = request.dependencies.updateSignaler(for: self)
        let calls = Current.systemStatus.phoneCalls()
        let state = PhoneCallState.reported(for: calls)

        return .value([with(WebhookSensor(
            name: "Phone Call",
            uniqueID: WebhookSensorId.phoneCall.rawValue,
            icon: Self.icon(for: state),
            state: state.rawValue
        )) {
            $0.Attributes = ["Calls": calls.filter { $0 != .ended }.count]
        }])
    }

    private static func icon(for state: PhoneCallState) -> String {
        switch state {
        case .idle, .ended: return "mdi:phone-hangup"
        case .ringing: return "mdi:phone-ring"
        case .dialing: return "mdi:phone-outgoing"
        case .active: return "mdi:phone-in-talk"
        case .onHold: return "mdi:phone-paused"
        }
    }
}
#endif
