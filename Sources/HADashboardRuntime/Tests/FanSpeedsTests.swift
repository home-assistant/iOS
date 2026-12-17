@testable import HADashboardRuntime
import Testing

/// A fan's speeds, as the frontend's `data/fan.ts` works them out. The cases are the frontend's
/// own tests.
struct FanSpeedsTests {
    @Test func theFeatureBitsAndDirectionsAreTheServers() {
        #expect(FanFeature.allCases.map(\.rawValue) == [1, 2, 4, 8, 16, 32])
        #expect(FanDirection.allCases.map(\.rawValue) == ["forward", "reverse"])
    }

    @Test func aSpeedIsToldApartByItsName() {
        let speeds: [FanSpeed] = [.off, .on, .low, .medium, .high, .numbered(4)]
        #expect(speeds.map(\.id) == ["off", "on", "low", "medium", "high", "4"])
        #expect(speeds.map(\.id).map(FanSpeed.init(id:)) == speeds)
        #expect(FanSpeed(id: "turbo") == nil)
    }

    @Test func aFewSpeedsHaveNames() {
        #expect(FanSpeeds.speeds(step: 100) == [.off, .on])
        #expect(FanSpeeds.speeds(step: 50) == [.off, .low, .high])
        #expect(FanSpeeds.speeds(step: 100.0 / 3) == [.off, .low, .medium, .high])
    }

    @Test func moreSpeedsHaveNumbers() {
        #expect(FanSpeeds.speeds(step: 25) == [.off, .numbered(1), .numbered(2), .numbered(3), .numbered(4)])
        #expect(FanSpeeds.speeds(step: 20)?.count == 6)
        #expect(FanSpeeds.speeds(step: 10)?.count == 11)
        #expect(FanSpeeds.speeds(step: 10)?.last == .numbered(10))
    }

    @Test func tooManySpeedsAreNotToldApart() {
        #expect(FanSpeeds.speeds(step: 100.0 / 11) == nil)
        #expect(FanSpeeds.speeds(step: nil) == nil)
    }

    @Test func buttonsUpToSixSpeedsAndASliderAbove() {
        #expect(FanSpeeds.showsButtons(step: 100))
        #expect(FanSpeeds.showsButtons(step: 20))
        #expect(!FanSpeeds.showsButtons(step: 100.0 / 6))
        #expect(!FanSpeeds.showsButtons(step: nil))
    }

    @Test func namedSpeedsGoToAPercentageAndBack() {
        let step = 100.0 / 3
        #expect(FanSpeeds.speed(forPercentage: 67, step: step) == .medium)
        #expect(FanSpeeds.percentage(for: .medium, step: step) == 66)
        #expect(FanSpeeds.speed(forPercentage: 66, step: step) == .medium)
    }

    @Test func numberedSpeedsGoToAPercentageAndBack() {
        #expect(FanSpeeds.speed(forPercentage: 0, step: 25) == .off)
        #expect(FanSpeeds.speed(forPercentage: 75, step: 25) == .numbered(3))
        #expect(FanSpeeds.percentage(for: .numbered(4), step: 25) == 100)
        #expect(FanSpeeds.percentage(for: .high, step: 25) == 0)
    }

    @Test func namedSpeedsHaveIconsAndNumberedOnesDoNot() {
        #expect(FanSpeeds.icon(for: .high, step: 100.0 / 3)?.name == MaterialDesignIcons.fanSpeed3Icon.name)
        #expect(FanSpeeds.icon(for: .high, step: 50)?.name == MaterialDesignIcons.fanSpeed2Icon.name)
        #expect(FanSpeeds.icon(for: .low, step: 50)?.name == MaterialDesignIcons.fanSpeed1Icon.name)
        #expect(FanSpeeds.icon(for: .off, step: 25)?.name == MaterialDesignIcons.fanOffIcon.name)
        #expect(FanSpeeds.icon(for: .on, step: 100)?.name == MaterialDesignIcons.fanIcon.name)
        #expect(FanSpeeds.icon(for: .numbered(2), step: 25) == nil)
    }
}
