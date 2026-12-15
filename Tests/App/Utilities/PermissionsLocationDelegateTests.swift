import CoreLocation
@testable import HomeAssistant
import SharedTesting
import Testing

/// The onboarding location request: it asks for when-in-use access first, then upgrades to
/// always, and reports each answer as a generic status, without a system prompt (the location
/// manager is a stub).
@MainActor
struct PermissionsLocationDelegateTests {
    private func delegate(
        status: CLAuthorizationStatus
    ) -> (PermissionsLocationDelegate, AuthorizationRequestingLocationManager) {
        let manager = AuthorizationRequestingLocationManager()
        manager.stubbedStatus = status
        let delegate = PermissionsLocationDelegate()
        delegate.locationManager = manager
        return (delegate, manager)
    }

    @Test func anUndecidedStatusAsksForWhenInUseAccess() {
        let (delegate, manager) = delegate(status: .notDetermined)
        var answers: [PermissionStatus] = []

        delegate.requestPermission { answers.append($0) }

        #expect(manager.whenInUseRequests == 1)
        #expect(manager.alwaysRequests == 0)
        #expect(manager.delegate === delegate)
        #expect(answers.isEmpty)
        #expect(!delegate.isAuthorized)
    }

    @Test func whenInUseAccessIsUpgradedToAlways() {
        let (delegate, manager) = delegate(status: .authorizedWhenInUse)
        var answers: [PermissionStatus] = []

        delegate.requestPermission { answers.append($0) }

        #expect(manager.alwaysRequests == 1)
        #expect(manager.whenInUseRequests == 0)
        #expect(answers.isEmpty)
        #expect(delegate.isAuthorized)
    }

    @Test(arguments: [
        (CLAuthorizationStatus.denied, PermissionStatus.denied),
        (.restricted, .restricted),
        (.authorizedAlways, .authorized),
    ])
    func aDecidedStatusIsReportedRightAway(_ status: CLAuthorizationStatus, _ expected: PermissionStatus) {
        let (delegate, manager) = delegate(status: status)
        var answers: [PermissionStatus] = []

        delegate.requestPermission { answers.append($0) }

        #expect(answers == [expected])
        #expect(manager.whenInUseRequests == 0)
        #expect(manager.alwaysRequests == 0)
        #expect(delegate.isAuthorized == (status == .authorizedAlways))
    }

    /// The answer to the prompt arrives through the delegate: undecided is not an answer, when in
    /// use is passed on and upgraded, anything else is passed on.
    @Test func theAnswerArrivesThroughTheDelegate() {
        let (delegate, manager) = delegate(status: .notDetermined)
        var answers: [PermissionStatus] = []
        delegate.completionHandler = { answers.append($0) }

        delegate.locationManagerDidChangeAuthorization(manager)
        #expect(answers.isEmpty)

        manager.stubbedStatus = .authorizedWhenInUse
        delegate.locationManagerDidChangeAuthorization(manager)
        #expect(answers == [.authorizedWhenInUse])
        #expect(manager.alwaysRequests == 1)

        manager.stubbedStatus = .authorizedAlways
        delegate.locationManagerDidChangeAuthorization(manager)
        #expect(answers == [.authorizedWhenInUse, .authorized])
    }

    /// The pre-iOS 14 callback reports the status it is handed, except undecided.
    @Test func theLegacyCallbackReportsTheStatusItIsHanded() {
        let (delegate, manager) = delegate(status: .notDetermined)
        var answers: [PermissionStatus] = []
        delegate.completionHandler = { answers.append($0) }

        delegate.locationManager(manager, didChangeAuthorization: .notDetermined)
        delegate.locationManager(manager, didChangeAuthorization: .denied)
        delegate.locationManager(manager, didChangeAuthorization: .authorizedAlways)

        #expect(answers == [.denied, .authorized])
    }

    /// Requesting location through the permission type goes through the shared delegate and
    /// reports on the main queue, releasing the delegate afterwards.
    @Test(.sharedState) func requestingLocationReportsThroughTheSharedDelegate() async throws {
        // A location permission the test host was denied would open Settings instead.
        try #require(PermissionType.location.status != .denied)
        let (delegate, _) = delegate(status: .authorizedAlways)
        PermissionsLocationDelegate.shared = delegate
        defer { PermissionsLocationDelegate.shared = nil }
        var result: (granted: Bool, status: PermissionStatus)?

        PermissionType.location.request { result = ($0, $1) }

        await #expect(LoadTolerantDeadline.waitUntil { result != nil })
        #expect(result?.granted == true)
        #expect(result?.status == .authorized)
        #expect(PermissionsLocationDelegate.shared == nil)
    }
}
