@testable import Shared
import Testing

/// Two favorites removed one right after the other: the answer to the first removal still has the second one.
struct WatchConfigPushAnswerTests {
    @Test(arguments: [nil, 1, 2] as [Double?])
    func theAnswerToWhatTheWatchStillHasIsAdopted(synced: Double?) {
        #expect(WatchConfigPushAnswer(sent: 2, local: 2, synced: synced) == .adopt)
    }

    @Test(arguments: [nil, 1, 2] as [Double?])
    func anEditMadeSinceIsKept(synced: Double?) {
        #expect(WatchConfigPushAnswer(sent: 2, local: 3, synced: synced) == .superseded)
    }

    @Test func anAnswerAfterALaterOneIsLeftAlone() {
        #expect(WatchConfigPushAnswer(sent: 2, local: 3, synced: 3) == .outdated)
    }
}
