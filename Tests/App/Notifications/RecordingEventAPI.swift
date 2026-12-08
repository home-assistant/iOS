import Foundation
import PromiseKit
@testable import Shared

/// An API that records the events and registration updates sent through it instead of sending them.
final class RecordingEventAPI: HomeAssistantAPI {
    private let lock = NSLock()
    private var recordedEvents: [(type: String, data: [String: Any])] = []
    private var recordedRegistrationUpdates = 0

    var events: [(type: String, data: [String: Any])] {
        lock.withLock { recordedEvents }
    }

    var registrationUpdates: Int {
        lock.withLock { recordedRegistrationUpdates }
    }

    override func CreateEvent(eventType: String, eventData: [String: Any]) -> Promise<Void> {
        lock.withLock { recordedEvents.append((eventType, eventData)) }
        // Fails, as it would with the server out of reach, so callers' error handling runs too.
        return Promise(error: URLError(.cannotConnectToHost))
    }

    override func updateRegistration() -> Promise<MobileAppRegistrationResponse> {
        lock.withLock { recordedRegistrationUpdates += 1 }
        return Promise(error: PMKError.cancelled)
    }
}
