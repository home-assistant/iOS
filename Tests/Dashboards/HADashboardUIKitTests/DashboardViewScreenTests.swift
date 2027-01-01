@testable import HADashboardUIKit
import Testing

/// A view whose server has yet to answer is drawn without colour and a little faded, and with
/// all of both once the server has. (A picture cannot hold this: the test renderer does not draw colour filters.)
struct DashboardViewScreenTests {
    @Test func aViewAwaitingTheServerHasNoColour() {
        #expect(DashboardViewScreen.saturation(whileWaitingFor: "Connecting…") == 0)
    }

    @Test func aViewTheServerAnsweredForHasItsColours() {
        #expect(DashboardViewScreen.saturation(whileWaitingFor: nil) == 1)
    }

    @Test func aViewAwaitingTheServerTakesNoTaps() {
        #expect(!DashboardViewScreen.allowsTaps(whileWaitingFor: "Connecting…"))
        #expect(DashboardViewScreen.allowsTaps(whileWaitingFor: nil))
    }

    @Test func aViewAwaitingTheServerIsALittleFaded() {
        #expect(DashboardViewScreen.opacity(whileWaitingFor: "Connecting…") == 0.8)
    }

    @Test func aViewTheServerAnsweredForIsNotFaded() {
        #expect(DashboardViewScreen.opacity(whileWaitingFor: nil) == 1)
    }
}
