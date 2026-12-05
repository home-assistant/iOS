import CoreLocation
import Foundation
@testable import Shared
import Testing

/// The Core Location–backed `LocationManager`: how it translates authorization, and the permission
/// change it broadcasts on the notification center it was given.
struct LocationManagerCoreLocationTests {
    @Test func everyAuthorizationStatusHasAPermissionState() {
        #expect(LocationPermissionState(from: .notDetermined) == .notDetermined)
        #expect(LocationPermissionState(from: .denied) == .denied)
        #expect(LocationPermissionState(from: .restricted) == .restricted)
        #expect(LocationPermissionState(from: .authorizedWhenInUse) == .authorizedWhenInUse)
        #expect(LocationPermissionState(from: .authorizedAlways) == .authorizedAlways)
    }

    @Test func theStateTravelsInTheNotificationsUserInfo() {
        let state = LocationPermissionState(userInfo: ["permissionState": LocationPermissionState.denied])
        #expect(state == .denied)
    }

    @Test func readsTheSystemsAuthorization() {
        let manager = LocationManager(notificationCenter: NotificationCenter())
        let system = CLLocationManager()
        #expect(manager.currentPermissionState == LocationPermissionState(from: system.authorizationStatus))
        #expect(manager.accuracyAuthorization == system.accuracyAuthorization)
        #expect(manager.isLocationServicesEnabled == CLLocationManager.locationServicesEnabled())
    }

    @Test func anAuthorizationChangeIsBroadcast() {
        let center = NotificationCenter()
        let manager = LocationManager(notificationCenter: center)
        var received: [LocationPermissionState] = []
        let token = center.addObserver(forName: .locationPermissionDidChange, object: manager, queue: nil) {
            received.append(LocationPermissionState(userInfo: $0.userInfo ?? [:]))
        }
        defer { center.removeObserver(token) }

        manager.locationManagerDidChangeAuthorization(CLLocationManager())
        manager.locationManager(CLLocationManager(), didFailWithError: CLError(.locationUnknown))

        #expect(!received.isEmpty)
        #expect(received.last == manager.currentPermissionState)
    }

    /// Asking while undecided shows the system prompt; once decided there is nothing to ask, so the
    /// current state is broadcast instead.
    @Test func askingForPermissionBroadcastsOnlyAnExistingDecision() {
        let center = NotificationCenter()
        let manager = LocationManager(notificationCenter: center)
        var received: [LocationPermissionState] = []
        let token = center.addObserver(forName: .locationPermissionDidChange, object: manager, queue: nil) {
            received.append(LocationPermissionState(userInfo: $0.userInfo ?? [:]))
        }
        defer { center.removeObserver(token) }

        manager.requestLocationPermission()

        if manager.currentPermissionState == .notDetermined {
            #expect(received.isEmpty)
        } else {
            #expect(received == [manager.currentPermissionState])
        }
    }
}
