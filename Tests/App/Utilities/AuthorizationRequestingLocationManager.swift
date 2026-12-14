import CoreLocation

/// A location manager with a fixed authorization status that records the authorization requests
/// made to it instead of showing the system prompt.
final class AuthorizationRequestingLocationManager: CLLocationManager {
    var stubbedStatus: CLAuthorizationStatus = .notDetermined
    private(set) var whenInUseRequests = 0
    private(set) var alwaysRequests = 0

    override var authorizationStatus: CLAuthorizationStatus {
        stubbedStatus
    }

    override func requestWhenInUseAuthorization() {
        whenInUseRequests += 1
    }

    override func requestAlwaysAuthorization() {
        alwaysRequests += 1
    }
}
