@testable import HADashboardUI
import Testing

/// What a cover can do and where it is, as the frontend's `data/cover.ts` reads it. The first
/// cases are the frontend's own tests.
struct CoverRulesTests {
    /// A cover whose slats open and close, and nothing else.
    private static let tiltFeatures = CoverFeature.openTilt.rawValue | CoverFeature.closeTilt.rawValue
        | CoverFeature.stopTilt.rawValue

    private func cover(_ state: String, _ features: Int, _ attributes: [String: Any] = [:]) -> CoverRules {
        CoverRules(
            state: state,
            attributes: attributes.merging(["supported_features": features]) { current, _ in current }
        )
    }

    // MARK: - Vocabulary

    @Test func theFeatureBitsStatesAndActionsAreTheServers() {
        #expect(CoverFeature.allCases.map(\.rawValue) == [1, 2, 4, 8, 16, 32, 64, 128])
        #expect(CoverState.allCases.map(\.rawValue) == [
            "open", "closed", "opening", "closing", "unknown", "unavailable",
        ])
        #expect(CoverAction.allCases.map(\.rawValue) == ["open", "close", "stop"])
    }

    @Test(arguments: [
        (CoverAction.open, HACoverControlMode.position, Service.openCover, CoverFeature.open),
        (.close, .position, .closeCover, .close), (.stop, .position, .stopCover, .stop),
        (.open, .tilt, .openCoverTilt, .openTilt), (.close, .tilt, .closeCoverTilt, .closeTilt),
        (.stop, .tilt, .stopCoverTilt, .stopTilt),
    ])
    func aButtonHasItsActionAndTheFeatureItNeeds(
        action: CoverAction,
        mode: HACoverControlMode,
        service: Service,
        feature: CoverFeature
    ) {
        #expect(CoverRules.service(for: action, mode: mode) == service)
        #expect(CoverRules.feature(for: action, mode: mode) == feature)
    }

    // MARK: - Where it is

    @Test func theStateTellsTheTiltOfACoverThatOnlyTilts() {
        #expect(cover("closed", Self.tiltFeatures).currentValue(.tilt) == 0)
        #expect(cover("opening", Self.tiltFeatures).currentValue(.tilt) == 0)
        #expect(cover("open", Self.tiltFeatures).currentValue(.tilt) == 100)
        #expect(cover("closing", Self.tiltFeatures).currentValue(.tilt) == 100)
    }

    @Test func anUnknownStateTellsNoTilt() {
        #expect(cover("unknown", Self.tiltFeatures).currentValue(.tilt) == nil)
        #expect(cover("unavailable", Self.tiltFeatures).currentValue(.tilt) == nil)
    }

    @Test func aReportedTiltWins() {
        #expect(cover("closed", Self.tiltFeatures, ["current_tilt_position": 30]).currentValue(.tilt) == 30)
    }

    @Test func theStateDoesNotTellTheTiltOfACoverThatAlsoMoves() {
        #expect(cover("closed", Self.tiltFeatures + CoverFeature.open.rawValue).currentValue(.tilt) == nil)
    }

    @Test func theStateDoesNotTellTheTiltOfACoverThatCanSetIt() {
        #expect(cover("closed", Self.tiltFeatures + CoverFeature.setTiltPosition.rawValue).currentValue(.tilt) == nil)
    }

    @Test func theStateTellsThePositionOfACoverThatReportsNone() {
        let features = CoverFeature.open.rawValue | CoverFeature.close.rawValue
        #expect(cover("closed", features).currentValue(.position) == 0)
        #expect(cover("open", features).currentValue(.position) == 100)
        #expect(cover("open", features, ["current_position": 40]).currentValue(.position) == 40)
        #expect(cover("open", features | CoverFeature.setPosition.rawValue).currentValue(.position) == nil)
    }

    // MARK: - What it has

    @Test func aCoverThatOnlyTiltsStartsOnItsTilt() {
        #expect(cover("open", Self.tiltFeatures).defaultMode == .tilt)
        #expect(cover("open", Self.tiltFeatures | CoverFeature.open.rawValue).defaultMode == .position)
        #expect(cover("open", 0).defaultMode == .position)
    }

    @Test func aValueCanBeSetWhereTheCoverSaysSo() {
        let positionOnly = cover("open", CoverFeature.setPosition.rawValue)
        #expect(positionOnly.canSetValue(.position))
        #expect(!positionOnly.canSetValue(.tilt))
        #expect(CoverRules.attribute(for: .position) == "current_position")
        #expect(CoverRules.attribute(for: .tilt) == "current_tilt_position")
    }

    // MARK: - Buttons

    @Test func aFullyOpenCoverCannotBeOpenedFurther() {
        let features = CoverFeature.open.rawValue | CoverFeature.close.rawValue | CoverFeature.stop.rawValue
        let open = cover("open", features, ["current_position": 100])
        #expect(!open.canPerform(.open, mode: .position))
        #expect(open.canPerform(.close, mode: .position))
        #expect(open.canPerform(.stop, mode: .position))
        // Without a position, only the position could say it is as open as it gets.
        #expect(cover("open", features).canPerform(.open, mode: .position))
        #expect(!cover("closed", features).canPerform(.close, mode: .position))
        #expect(!cover("opening", features).canPerform(.open, mode: .position))
    }

    @Test func anAssumedStateLeavesEveryButtonLive() {
        let assumed = cover("open", 3, ["current_position": 100, "assumed_state": true])
        #expect(assumed.canPerform(.open, mode: .position))
        #expect(assumed.canPerform(.close, mode: .position))
    }

    @Test func anUnavailableCoverHasNoLiveButton() {
        let unavailable = cover("unavailable", 11)
        for action in CoverAction.allCases {
            #expect(!unavailable.canPerform(action, mode: .position))
        }
    }

    @Test func tiltButtonsFollowTheOpenAndClosedTilts() {
        let features = Self.tiltFeatures | CoverFeature.setTiltPosition.rawValue
        #expect(!cover("open", features, ["current_tilt_position": 100]).canPerform(.open, mode: .tilt))
        #expect(!cover("open", features, ["current_tilt_position": 0]).canPerform(.close, mode: .tilt))
        let halfOpen = cover("open", features, ["current_tilt_position": 50, "open_tilt_position": 50])
        #expect(!halfOpen.canPerform(.open, mode: .tilt))
        #expect(halfOpen.canPerform(.close, mode: .tilt))
    }

    // MARK: - Slats

    @Test func slatsAreMostOpenAtTheirOpenTilt() {
        let plain = cover("open", Self.tiltFeatures)
        #expect(plain.tiltOpenness(100) == 100)
        #expect(plain.tiltOpenness(0) == 0)
        #expect(plain.tiltOpenness(50) == 50)
        // Slats that are open half way through their travel close again beyond it.
        let venetian = cover("open", Self.tiltFeatures, ["open_tilt_position": 50])
        #expect(venetian.tiltOpenness(50) == 100)
        #expect(venetian.tiltOpenness(0) == 0)
        #expect(venetian.tiltOpenness(100) == 0)
        #expect(venetian.tiltOpenness(75) == 50)
    }

    @Test func slatsWithAnglesOfTheirOwnUseThem() {
        let angled = cover("open", Self.tiltFeatures, ["tilt_start_angle": -90, "tilt_end_angle": 0])
        #expect(angled.tiltAngle(0) == -90)
        #expect(angled.tiltAngle(100) == 0)
        #expect(angled.tiltOpenness(50) == 50)
    }

    // MARK: - Shapes

    @Test(arguments: [
        ("awning", HACoverShape.awning), ("blind", .venetian), ("curtain", .curtain), ("garage", .garage),
        ("gate", .gate), ("shade", .roller), ("shutter", .shutter), ("window", .panel), ("door", .panel),
        ("something_new", .panel),
    ])
    func aCoverIsDrawnByItsClass(deviceClass: String, shape: HACoverShape) {
        #expect(DeviceClass.coverShape(deviceClass, mode: .position) == shape)
        #expect(DeviceClass.coverShape(deviceClass, mode: .tilt) == .slats)
    }

    @Test func aCoverWithNoClassIsAPanel() {
        #expect(DeviceClass.coverShape(nil, mode: .position) == .panel)
    }

    // MARK: - Requests

    @MainActor @Test func aRequestLastsUntilTheCoverGetsThere() {
        let tracker = CoverRequestTracker()
        let features = CoverFeature.setPosition.rawValue
        tracker.didSend(value: 70, mode: .position, cover: cover("open", features, ["current_position": 40]))
        #expect(tracker.request == CoverRequest(mode: .position, value: 70))
        tracker.stateDidChange(cover("opening", features, ["current_position": 55]))
        #expect(tracker.request != nil)
        tracker.stateDidChange(cover("open", features, ["current_position": 70]))
        #expect(tracker.request == nil)
    }

    @MainActor @Test func aRequestEndsWhenTheCoverStopsElsewhere() {
        let tracker = CoverRequestTracker()
        let features = CoverFeature.setPosition.rawValue
        tracker.didSend(value: 70, mode: .position, cover: cover("open", features, ["current_position": 40]))
        tracker.stateDidChange(cover("opening", features, ["current_position": 50]))
        tracker.stateDidChange(cover("open", features, ["current_position": 60]))
        #expect(tracker.request == nil)
    }

    @MainActor @Test func askingForWhereTheCoverIsAsksNothing() {
        let tracker = CoverRequestTracker()
        tracker.didSend(value: 40, mode: .position, cover: cover("open", 4, ["current_position": 40]))
        #expect(tracker.request == nil)
    }

    @MainActor @Test func aButtonAsksForWhereItLeadsAndStopEndsIt() {
        let tracker = CoverRequestTracker()
        let closed = cover("closed", 11)
        tracker.didSend(.open, mode: .position, cover: closed)
        #expect(tracker.request == CoverRequest(mode: .position, value: 100))
        tracker.didSend(.stop, mode: .tilt, cover: closed)
        #expect(tracker.request != nil)
        tracker.didSend(.stop, mode: .position, cover: closed)
        #expect(tracker.request == nil)
    }
}
