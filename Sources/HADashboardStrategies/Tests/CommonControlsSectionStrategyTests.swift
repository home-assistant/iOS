import HADashboardKit
@testable import HADashboardStrategies
import Testing

/// The favorites section: what the user pinned, then what the usage prediction integration
/// suggests, in tile-sized slots.
struct CommonControlsSectionStrategyTests {
    private let heading: HADashboardValue = ["type": "heading", "heading": "Favorites"]

    private func generate(
        limit: Int = 8,
        pinned: [String] = [],
        hideEmpty: Bool = true,
        hass: HomeAssistantSnapshot = FixtureHome.withPredictions
    ) -> CommonControlsSectionStrategy.Result {
        CommonControlsSectionStrategy.generate(
            limit: limit,
            includedEntities: pinned,
            hideEmpty: hideEmpty,
            heading: heading,
            hass: hass,
            strings: HomeDashboardStrings()
        )
    }

    @Test func aCameraTakesTwoSlotsAndWhatDoesNotFitIsSkipped() {
        // light.kitchen (1) and the camera (2) fill three slots; the coffee machine is left out.
        #expect(generate(limit: 3).section.cardEntities == ["light.kitchen", "camera.driveway"])
        // With two slots the camera does not fit after the light, but the coffee machine does.
        #expect(generate(limit: 2).section.cardEntities == ["light.kitchen", "switch.coffee_machine"])
    }

    @Test func pinnedEntitiesComeFirstAndAreNotSuggestedAgain() {
        let result = generate(pinned: ["switch.coffee_machine", "light.kitchen"])
        #expect(result.section.cardEntities == ["switch.coffee_machine", "light.kitchen", "camera.driveway"])
        #expect(!result.isDisabled)
    }

    @Test func pinnedEntitiesThatFillTheLimitLeaveNoRoomForSuggestions() {
        #expect(generate(limit: 1, pinned: ["lock.garage"]).section.cardEntities == ["lock.garage"])
    }

    @Test func pinnedEntitiesThatAreGoneAreLeftOut() {
        #expect(generate(limit: 1, pinned: ["lock.gone", "lock.garage"]).section.cardEntities == ["lock.garage"])
    }

    @Test func withoutTheIntegrationTheSectionSaysSo() {
        let result = generate(hass: FixtureHome.snapshot)
        #expect(result.isDisabled)
        #expect(result.section.list("cards").last?["content"]?.stringValue
            == "Usage Prediction integration is not loaded.")
        #expect(!generate(hideEmpty: false, hass: FixtureHome.snapshot).isDisabled)
    }

    @Test func withNothingPredictedYetTheSectionSaysItWillFillUp() {
        var hass = FixtureHome.withPredictions
        hass.predictedCommonControls = nil
        let result = generate(hass: hass)
        #expect(result.isDisabled)
        #expect(result.section.cardTypes == ["heading", "markdown"])
    }
}
