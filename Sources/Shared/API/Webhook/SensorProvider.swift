import CoreLocation
import Foundation
import PromiseKit

public struct SensorProviderRequest {
    public enum Reason: Equatable {
        case registration
        case trigger(String)
    }

    public var reason: Reason
    public var dependencies: SensorProviderDependencies
    public var location: CLLocation?
    public var serverVersion: Version

    public init(
        reason: Reason,
        dependencies: SensorProviderDependencies,
        location: CLLocation?,
        serverVersion: Version
    ) {
        self.reason = reason
        self.dependencies = dependencies
        self.location = location
        self.serverVersion = serverVersion
    }

    var lastUpdateReason: String {
        switch reason {
        case .registration:
            return "registration"
        case let .trigger(reason):
            return reason
        }
    }
}

public protocol SensorProvider: AnyObject {
    init(request: SensorProviderRequest)
    func sensors() -> Promise<[WebhookSensor]>
}

/// A provider whose state lives only in the app process's memory, such as kiosk mode or the camera.
///
/// App extensions like Local Push send sensor updates too, but with their own copy of `Current`, where this
/// state is never set and reads as its defaults. They leave these providers out, so they never overwrite
/// what the app reported.
public protocol AppProcessSensorProvider: SensorProvider {}
