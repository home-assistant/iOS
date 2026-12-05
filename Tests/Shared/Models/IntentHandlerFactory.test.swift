import Intents
@testable import Shared
import Testing

struct IntentHandlerFactoryTests {
    @Test func focusStatusSharingHasItsOwnHandler() {
        #expect(IntentHandlerFactory.handler(for: INShareFocusStatusIntent()) is FocusStatusIntentHandler)
    }

    @Test func anyOtherIntentIsAnsweredByTheFactory() {
        #expect(IntentHandlerFactory.handler(for: INIntent()) is IntentHandlerFactory.Type)
    }

    @Test func focusAuthorizationMapsEveryStatus() {
        typealias Status = FocusStatusWrapper.AuthorizationStatus
        #expect(Status(authorizationStatus: .notDetermined) == .notDetermined)
        #expect(Status(authorizationStatus: .restricted) == .restricted)
        #expect(Status(authorizationStatus: .denied) == .denied)
        #expect(Status(authorizationStatus: .authorized) == .authorized)
    }
}
