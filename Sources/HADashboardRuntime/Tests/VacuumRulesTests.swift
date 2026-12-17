@testable import HADashboardRuntime
import Testing

/// What a vacuum's details offer, against the frontend's `data/vacuum.ts` and `more-info-vacuum`.
struct VacuumRulesTests {
    private func rules(_ state: String, _ features: [VacuumFeature]) -> VacuumRules {
        VacuumRules(state: state, features: features.reduce(0) { $0 | $1.rawValue })
    }

    @Test func theFeatureBitsAreTheFrontends() {
        #expect(VacuumFeature.allCases.map(\.rawValue) == [
            1, 2, 4, 8, 16, 32, 128, 256, 512, 1024, 2048, 4096, 8192, 16384,
        ])
    }

    @Test(arguments: [
        ("cleaning", true), ("on", true), ("docked", false), ("paused", false), ("returning", false),
        ("idle", false), ("off", false), ("error", false), ("unavailable", false),
    ])
    func aVacuumIsCleaningWhileItSaysSoOrIsOn(state: String, expected: Bool) {
        #expect(rules(state, []).isCleaning == expected)
    }

    @Test(arguments: [
        ("cleaning", true), ("paused", true), ("returning", true), ("error", true), ("on", true),
        ("docked", false), ("off", false), ("idle", false), ("unavailable", false),
    ])
    func stopIsOfferedUnlessTheVacuumRests(state: String, expected: Bool) {
        #expect(rules(state, [.stop]).canStop == expected)
    }

    @Test(arguments: [
        ("cleaning", true), ("docked", true), ("idle", true), ("returning", false), ("unavailable", false),
    ])
    func returningHomeIsOfferedUnlessItIsOnItsWay(state: String, expected: Bool) {
        #expect(rules(state, [.returnHome]).canReturnHome == expected)
    }

    @Test func oneButtonStartsAndPauses() {
        let docked = rules("docked", [.state, .start, .pause])
        #expect(docked.hasStartPause)
        #expect(!docked.showsPause)
        #expect(docked.startPauseService == .start)

        let cleaning = rules("cleaning", [.state, .start, .pause])
        #expect(cleaning.showsPause)
        #expect(cleaning.startPauseService == .pause)

        #expect(!rules("docked", [.stop]).hasStartPause)
    }

    @Test func aCleaningVacuumIsAskedToPauseWhateverItsButtonShows() {
        let cleaning = rules("cleaning", [.state, .start])
        #expect(!cleaning.showsPause)
        #expect(cleaning.startPauseService == .pause)
    }

    @Test func anOldVacuumTogglesWithOneService() {
        let old = rules("on", [.turnOn, .turnOff, .pause])
        #expect(old.usesLegacyStartPause)
        #expect(!old.showsPause)
        #expect(old.startPauseService == .startPause)
        #expect(!old.isStartPauseDisabled)
    }

    @Test func aVacuumOutOfReachTakesNoCommand() {
        let gone = rules("unavailable", [.state, .start, .pause, .stop, .returnHome])
        #expect(gone.isStartPauseDisabled)
        #expect(!gone.canStop)
        #expect(!gone.canReturnHome)
    }
}
