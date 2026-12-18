import Foundation
@testable import HADashboardRuntime
import HAKit
import Testing

/// The rules of the features for covers, valves, locks, updates, buttons and dates, as the
/// frontend's `card-features` have them.
struct CoverValveActionFeaturesTests {
    private static let strings = DashboardStrings()

    // MARK: - Position sliders

    @Test func aCoversPositionSliderIsAtZeroWhileClosedAndSendsThePosition() throws {
        let slider = try #require(PositionSliderFeature(kind: .coverPosition))
        let open = try #require(Fixtures.entity("cover.blinds", "open", [
            "supported_features": 15, "current_position": 63.6,
        ]))
        #expect(slider.supports(open))
        #expect(slider.value(of: open) == 64)
        #expect(!slider.isTilt)
        #expect(slider.service == .setCoverPosition)
        #expect(slider.data(for: 40) == ["position": .number(40)])

        // A closed cover is at zero whatever it says; one with no position too.
        let closed = try #require(Fixtures.entity("cover.blinds", "closed", [
            "supported_features": 15, "current_position": 30,
        ]))
        #expect(slider.value(of: closed) == 0)
        let silent = try #require(Fixtures.entity("cover.blinds", "open", ["supported_features": 15]))
        #expect(slider.value(of: silent) == 0)

        // No set position (open, close and stop only), or not a cover.
        #expect(try !slider.supports(#require(Fixtures.entity("cover.garage", "open", ["supported_features": 11]))))
        #expect(try !slider.supports(#require(Fixtures.entity("valve.water", "open", ["supported_features": 4]))))
        #expect(try slider.isDisabled(#require(Fixtures.entity("cover.blinds", "unavailable", [:]))))
        #expect(!slider.isDisabled(closed))
    }

    @Test func aTiltSliderReadsTheSlatsWhateverTheCoverIs() throws {
        let slider = try #require(PositionSliderFeature(kind: .coverTiltPosition))
        let closed = try #require(Fixtures.entity("cover.blinds", "closed", [
            "supported_features": 128, "current_tilt_position": 30,
        ]))
        #expect(slider.supports(closed))
        #expect(slider.isTilt)
        #expect(slider.value(of: closed) == 30)
        #expect(slider.service == .setCoverTiltPosition)
        #expect(slider.data(for: 70) == ["tilt_position": .number(70)])
        // Set position is not set tilt position.
        #expect(try !slider.supports(#require(Fixtures.entity("cover.blinds", "open", ["supported_features": 4]))))
    }

    @Test func aValvesPositionSliderIsTheValvesOwn() throws {
        let slider = try #require(PositionSliderFeature(kind: .valvePosition))
        let valve = try #require(Fixtures.entity("valve.water", "open", [
            "supported_features": 4, "current_position": 50,
        ]))
        #expect(slider.supports(valve))
        #expect(slider.value(of: valve) == 50)
        #expect(slider.domain == .valve)
        #expect(slider.service == .setValvePosition)
        #expect(slider.data(for: 20) == ["position": .number(20)])
        #expect(try !slider.supports(#require(Fixtures.entity("valve.water", "open", ["supported_features": 3]))))
        #expect(PositionSliderFeature(kind: .coverOpenClose) == nil)
    }

    // MARK: - Favourite positions

    @Test func favouritesAreTheSavedOnesNormalizedOrTheDefaults() throws {
        let favorites = try #require(FavoritePositionsFeature(kind: .coverPositionFavorite))
        #expect(favorites.positions(settings: nil) == [0, 25, 75, 100])
        let settings: HADashboardValue = [
            "options": ["cover": ["favorite_positions": [10, 120, 10, "50", "high", -5]]],
        ]
        #expect(favorites.positions(settings: settings) == [10, 100, 50, 0])
        // An entry with no favourites of its own gets the defaults; one that saved none, none.
        #expect(favorites.positions(settings: ["options": ["cover": [:]]]) == [0, 25, 75, 100])
        #expect(favorites.positions(settings: ["options": ["cover": ["favorite_positions": []]]]).isEmpty)
    }

    @Test func tiltAndValveFavouritesAreReadFromTheirOwnOptions() throws {
        let tilt = try #require(FavoritePositionsFeature(kind: .coverTiltFavorite))
        let settings: HADashboardValue = [
            "options": ["cover": ["favorite_positions": [10], "favorite_tilt_positions": [40, 60]]],
        ]
        #expect(tilt.positions(settings: settings) == [40, 60])
        #expect(tilt.data(for: 40) == ["tilt_position": .number(40)])
        #expect(tilt.service == .setCoverTiltPosition)
        let cover = try #require(Fixtures.entity("cover.blinds", "open", [
            "supported_features": 128, "current_tilt_position": 60,
        ]))
        #expect(tilt.supports(cover))
        #expect(tilt.value(of: cover) == 60)

        let valve = try #require(FavoritePositionsFeature(kind: .valvePositionFavorite))
        #expect(valve.positions(settings: ["options": ["valve": ["favorite_positions": [30]]]]) == [30])
        #expect(valve.service == .setValvePosition)
        #expect(valve.data(for: 30) == ["position": .number(30)])
        #expect(try valve.supports(#require(Fixtures.entity("valve.water", "closed", ["supported_features": 4]))))
        #expect(try !valve.supports(#require(Fixtures.entity("cover.blinds", "closed", ["supported_features": 4]))))
        #expect(try valve.isDisabled(#require(Fixtures.entity("valve.water", "unavailable", [:]))))
    }

    @Test func asManyFavouritesShowAsFitThirtyPointsEach() {
        #expect(FavoritePositionsFeature.visibleCount(width: 10) == 1)
        #expect(FavoritePositionsFeature.visibleCount(width: 89) == 2)
        #expect(FavoritePositionsFeature.visibleCount(width: 300) == 10)
        #expect(FavoritePositionsFeature.text(25) == "25%")
        #expect(FavoritePositionsFeature.text(12.5) == "12.5%")
        #expect(FavoritePositionsFeature.minimumOptionWidth == 30)
    }

    // MARK: - Cover tilt and valve buttons

    @Test func aCoversTiltButtonsAreTheOnesItSupports() throws {
        // Open, close and stop tilt.
        let cover = try #require(Fixtures.entity("cover.blinds", "open", [
            "supported_features": 16 | 32 | 64, "current_tilt_position": 100,
        ]))
        let buttons = FeatureCommands.coverTilt(cover, strings: Self.strings)
        #expect(buttons == [
            FeatureCommandButton(
                id: "open", icon: .arrowTopRightIcon, label: "Open cover tilt", service: .openCoverTilt,
                isDisabled: true
            ),
            FeatureCommandButton(
                id: "stop", icon: .stopIcon, label: "Stop cover", service: .stopCoverTilt, isDisabled: false
            ),
            FeatureCommandButton(
                id: "close", icon: .arrowBottomLeftIcon, label: "Close cover tilt", service: .closeCoverTilt,
                isDisabled: false
            ),
        ])

        // Stopping alone is not enough for the feature.
        let stopOnly = try #require(Fixtures.entity("cover.blinds", "open", ["supported_features": 64]))
        #expect(FeatureCommands.coverTilt(stopOnly, strings: Self.strings).isEmpty)
        // An assumed state can always be asked; unavailable never.
        let closeOnly = try #require(Fixtures.entity("cover.blinds", "open", [
            "supported_features": 32, "current_tilt_position": 0, "assumed_state": true,
        ]))
        #expect(FeatureCommands.coverTilt(closeOnly, strings: Self.strings).map(\.isDisabled) == [false])
        let unavailable = try #require(Fixtures.entity("cover.blinds", "unavailable", ["supported_features": 112]))
        #expect(FeatureCommands.coverTilt(unavailable, strings: Self.strings).map(\.isDisabled) == [true, true, true])
    }

    @Test func aValveIsASwitchUnlessItCannotTellWhereItIs() throws {
        #expect(try ValveOpenCloseFeature.supports(#require(Fixtures.entity("valve.water", "open", [
            "supported_features": 1,
        ]))))
        #expect(try !ValveOpenCloseFeature.supports(#require(Fixtures.entity("valve.water", "open", [
            "supported_features": 4 | 8,
        ]))))
        let closing = try ValveOpenCloseFeature(#require(Fixtures.entity("valve.water", "closing", [
            "supported_features": 3,
        ])))
        #expect(!closing.drawsButtons)
        #expect(closing.isOpen)
        #expect(ValveOpenCloseFeature.service(opening: true) == .openValve)
        #expect(ValveOpenCloseFeature.service(opening: false) == .closeValve)
        #expect(try ValveOpenCloseFeature(#require(Fixtures.entity("valve.water", "unknown", [:]))).drawsButtons)
    }

    @Test func aValveThatAssumesItsStateGetsCloseStopAndOpen() throws {
        let valve = try ValveOpenCloseFeature(#require(Fixtures.entity("valve.water", "closed", [
            "supported_features": 1 | 2 | 8, "assumed_state": true,
        ])))
        #expect(valve.drawsButtons)
        #expect(valve.isClosed)
        #expect(valve.isActive(.close))
        #expect(!valve.isActive(.open))
        #expect(valve.buttons(strings: Self.strings) == [
            FeatureCommandButton(
                id: "close", icon: .valveClosedIcon, label: "Close valve", service: .closeValve, isDisabled: false
            ),
            FeatureCommandButton(
                id: "stop", icon: .stopIcon, label: "Stop valve", service: .stopValve, isDisabled: false
            ),
            FeatureCommandButton(
                id: "open", icon: .valveOpenIcon, label: "Open valve", service: .openValve, isDisabled: false
            ),
        ])
        // Without an assumed state, a closed valve cannot be closed more.
        let known = try ValveOpenCloseFeature(#require(Fixtures.entity("valve.water", "closed", [
            "supported_features": 1 | 2,
        ])))
        #expect(known.buttons(strings: Self.strings).map(\.isDisabled) == [true, false])
    }

    // MARK: - Lock

    @Test func aLockOpensItsDoorWhenItCanAndIsNotBusy() throws {
        let locked = try #require(Fixtures.entity("lock.front", "locked", ["supported_features": 1]))
        #expect(LockOpenDoorFeature.supports(locked))
        #expect(LockOpenDoorFeature.canOpen(locked))
        #expect(!LockOpenDoorFeature.needsCode(locked))
        #expect(try !LockOpenDoorFeature.supports(#require(Fixtures.entity("lock.front", "locked", [:]))))
        for state in ["open", "opening", "unlocking", "locking", "unavailable"] {
            #expect(try !LockOpenDoorFeature.canOpen(#require(Fixtures.entity("lock.front", state, [
                "supported_features": 1,
            ]))))
        }
        #expect(try LockOpenDoorFeature.canOpen(#require(Fixtures.entity("lock.front", "open", [
            "supported_features": 1, "assumed_state": true,
        ]))))
        #expect(try LockOpenDoorFeature.needsCode(#require(Fixtures.entity("lock.front", "locked", [
            "code_format": "^\\d{4}$",
        ]))))
    }

    @Test func theOpenButtonAsksFirstAndSaysItIsDone() {
        #expect(LockOpenDoorStep.normal.afterTap.step == .confirm)
        #expect(!LockOpenDoorStep.normal.afterTap.opens)
        #expect(LockOpenDoorStep.confirm.afterTap.step == .done)
        #expect(LockOpenDoorStep.confirm.afterTap.opens)
        #expect(LockOpenDoorStep.normal.timeout == nil)
        #expect(LockOpenDoorStep.confirm.timeout == .seconds(5))
        #expect(LockOpenDoorStep.done.timeout == .seconds(2))
        #expect(LockOpenDoorStep.allCases.map(\.rawValue) == ["normal", "confirm", "done"])
    }

    // MARK: - Button

    @Test func aButtonPressesAndAScriptOrSceneTurnsOnWithTheVariables() throws {
        #expect(ButtonFeature.domains.map(\.rawValue) == ["button", "input_button", "scene", "script"])
        #expect(ButtonFeature.service(for: .button) == .press)
        #expect(ButtonFeature.service(for: .inputButton) == .press)
        #expect(ButtonFeature.service(for: .scene) == .turnOn)
        #expect(ButtonFeature.service(for: .script) == .turnOn)
        #expect(ButtonFeature.data(nil).isEmpty)
        #expect(ButtonFeature.data(.null).isEmpty)
        #expect(ButtonFeature.data(["speed": 2]) == ["variables": ["speed": 2]])
        #expect(ButtonFeature.label(actionName: nil, strings: Self.strings) == "Press")
        #expect(ButtonFeature.label(actionName: "Ring", strings: Self.strings) == "Ring")
        #expect(try ButtonFeature.supports(#require(Fixtures.entity("script.goodnight", "off", [:]))))
        #expect(try !ButtonFeature.supports(#require(Fixtures.entity("switch.plug", "off", [:]))))
        #expect(try ButtonFeature.isDisabled(#require(Fixtures.entity("button.ring", "unavailable", [:]))))
    }

    @Test func aScriptThatNeedsAValueTheFeatureDoesNotGiveIsOpened() {
        let script: HADashboardValue = [
            "fields": ["speed": ["required": true], "colour": ["required": false]],
        ]
        #expect(ButtonFeature.needsFields(configuration: script, data: nil))
        #expect(ButtonFeature.needsFields(configuration: script, data: ["colour": "red"]))
        #expect(!ButtonFeature.needsFields(configuration: script, data: ["speed": 2]))
        // A field given as null was still given, as the frontend checks against undefined.
        #expect(!ButtonFeature.needsFields(configuration: script, data: .object(["speed": .null])))
        #expect(!ButtonFeature.needsFields(configuration: ["fields": ["colour": [:]]], data: nil))
        #expect(!ButtonFeature.needsFields(configuration: nil, data: nil))
    }

    // MARK: - Update

    @Test func anUpdateCanBeInstalledOrSkippedWhileOneIsWaiting() throws {
        let waiting = try #require(Fixtures.entity("update.core", "on", [
            "supported_features": 1, "latest_version": "2", "installed_version": "1",
        ]))
        #expect(UpdateActionsFeature.supports(waiting))
        #expect(!UpdateActionsFeature.isInstallDisabled(waiting))
        #expect(!UpdateActionsFeature.isSkipDisabled(waiting))

        // Skipped: it can still be installed, not skipped again.
        let skipped = try #require(Fixtures.entity("update.core", "off", [
            "supported_features": 1, "latest_version": "2", "skipped_version": "2",
        ]))
        #expect(!UpdateActionsFeature.isInstallDisabled(skipped))
        #expect(UpdateActionsFeature.isSkipDisabled(skipped))

        let upToDate = try #require(Fixtures.entity("update.core", "off", ["supported_features": 1]))
        #expect(UpdateActionsFeature.isInstallDisabled(upToDate))
        #expect(UpdateActionsFeature.isSkipDisabled(upToDate))

        let installing = try #require(Fixtures.entity("update.core", "on", [
            "supported_features": 1, "in_progress": true,
        ]))
        #expect(UpdateActionsFeature.isInstallDisabled(installing))
        #expect(UpdateActionsFeature.isSkipDisabled(installing))

        #expect(try !UpdateActionsFeature.supports(#require(Fixtures.entity("update.core", "on", [:]))))
    }

    @Test func installBacksUpOnlyWhenTheUpdateCanAndTheFeatureSaysSo() throws {
        let backup = try #require(Fixtures.entity("update.core", "on", ["supported_features": 1 | 8]))
        #expect(UpdateActionsFeature.install(backup, backup: .yes) == .install(backup: true))
        #expect(UpdateActionsFeature.install(backup, backup: .no) == .install(backup: false))
        #expect(UpdateActionsFeature.install(backup, backup: nil) == .install(backup: false))
        #expect(UpdateActionsFeature.install(backup, backup: .unknown) == .install(backup: false))
        #expect(UpdateActionsFeature.install(backup, backup: .ask) == .ask)

        let noBackup = try #require(Fixtures.entity("update.app", "on", ["supported_features": 1]))
        #expect(UpdateActionsFeature.install(noBackup, backup: .yes) == .install(backup: false))
        #expect(UpdateActionsFeature.install(noBackup, backup: .ask) == .install(backup: false))
        #expect(UpdateActionsFeature.installData(backup: true) == ["backup": .bool(true)])
    }

    // MARK: - Date

    @Test func aDateIsSetOnTheEntitiesThatHoldOne() throws {
        #expect(try DateSetFeature.supports(#require(Fixtures.entity("date.birthday", "2026-12-17", [:]))))
        #expect(try DateSetFeature.supports(#require(Fixtures.entity("datetime.alarm", "unknown", [:]))))
        #expect(try DateSetFeature.supports(#require(Fixtures.entity("input_datetime.trip", "2026-12-17", [
            "has_date": true,
        ]))))
        #expect(try !DateSetFeature.supports(#require(Fixtures.entity("input_datetime.wake", "07:00:00", [
            "has_date": false, "has_time": true,
        ]))))
        #expect(try !DateSetFeature.supports(#require(Fixtures.entity("time.wake", "07:00:00", [:]))))
        #expect(try DateSetFeature.isDisabled(#require(Fixtures.entity("date.birthday", "unknown", [:]))))
        #expect(try DateSetFeature.isDisabled(#require(Fixtures.entity("date.birthday", "unavailable", [:]))))
        #expect(DateSetFeature.earliestDay.text == "1970-01-01")
    }

    @Test func theDayIsSentAsEachDomainTakesIt() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "Europe/Amsterdam"))
        let day = DateTimeEntityValue.Day(year: 2027, month: 1, day: 5)

        let date = try #require(Fixtures.entity("date.birthday", "2026-12-17", [:]))
        #expect(DateSetFeature.day(of: date, calendar: calendar) == .init(year: 2026, month: 12, day: 17))
        let dateRequest = try #require(DateSetFeature.request(day, for: date, calendar: calendar))
        #expect(dateRequest.service == .setValue)
        #expect(dateRequest.data == ["date": .string("2027-01-05")])

        // The date alone, though the helper also holds a time.
        let helper = try #require(Fixtures.entity("input_datetime.trip", "2026-12-17 08:00:00", [
            "has_date": true, "has_time": true,
        ]))
        let helperRequest = try #require(DateSetFeature.request(day, for: helper, calendar: calendar))
        #expect(helperRequest.service == .setDatetime)
        #expect(helperRequest.data == ["date": .string("2027-01-05")])

        // The time of day stays on the local clock (07:30 in Amsterdam), and goes out in UTC.
        let instant = try #require(Fixtures.entity("datetime.alarm", "2026-12-17T06:30:00+00:00", [:]))
        #expect(DateSetFeature.day(of: instant, calendar: calendar) == .init(year: 2026, month: 12, day: 17))
        let instantRequest = try #require(DateSetFeature.request(day, for: instant, calendar: calendar))
        #expect(instantRequest.service == .setValue)
        #expect(instantRequest.data == ["datetime": .string("2027-01-05T06:30:00.000Z")])

        let broken = try #require(Fixtures.entity("datetime.alarm", "unknown", [:]))
        #expect(DateSetFeature.request(day, for: broken, calendar: calendar) == nil)
    }

    // MARK: - Colours

    @Test func aClosedCoversSliderTakesItsOpenColour() throws {
        let presenter = DashboardEntityPresenter(
            hass: HomeAssistantSnapshot(),
            strings: Self.strings,
            describer: DashboardEntityDescriber()
        )
        let closed = try #require(Fixtures.entity("cover.garage", "closed", ["device_class": "garage"]))
        #expect(presenter.themedColor(entity: closed, inactiveAs: "open") == DashboardEntityColor(
            isActive: false,
            themeVariables: [
                "--state-cover-garage-closed-color",
                "--state-cover-closed-color",
                "--state-cover-garage-open-color",
                "--state-cover-open-color",
                "--state-cover-active-color",
                "--state-active-color",
            ],
            fallback: .icon
        ))
        // Open, it is its own colour.
        let open = try #require(Fixtures.entity("cover.garage", "open", ["device_class": "garage"]))
        #expect(presenter.themedColor(entity: open, inactiveAs: "open") == presenter.themedColor(entity: open))
        #expect(presenter.themedColor(entity: closed, inState: "closed").themeVariables
            .last == "--state-inactive-color")
    }
}
