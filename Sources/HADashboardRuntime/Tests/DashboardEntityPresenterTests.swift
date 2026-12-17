import Foundation
@testable import HADashboardRuntime
import HAKit
import Testing

/// What a card shows of an entity: the name the registries give it, the line about its state, the
/// icon its configuration, its integration or its domain gives it, and whether it counts as on.
@MainActor
struct DashboardEntityPresenterTests {
    private let hass = HomeAssistantSnapshot(
        entities: [
            // Named after its device, with a name of its own.
            DashboardEntityRegistryEntry(
                entityId: "light.counter",
                deviceId: "bulb",
                platform: "hue",
                name: "Light",
                hasEntityName: true,
                translationKey: "bulb"
            ),
            // The main feature of its device: no name of its own.
            DashboardEntityRegistryEntry(entityId: "switch.plug", deviceId: "plug", hasEntityName: true),
            // An older integration: the device's name is written into the entity's.
            DashboardEntityRegistryEntry(entityId: "sensor.plug_power", deviceId: "plug", name: "Plug power"),
            DashboardEntityRegistryEntry(entityId: "sensor.hall", areaId: "hall", icon: "mdi:thermometer"),
        ],
        devices: [
            DashboardDevice(id: "bulb", name: "Hue bulb", nameByUser: "Counter", areaId: "kitchen"),
            DashboardDevice(id: "plug", name: "Plug", areaId: "kitchen"),
        ],
        areas: [
            DashboardArea(areaId: "kitchen", name: "Kitchen", floorId: "ground"),
            DashboardArea(areaId: "hall", name: "Hall"),
        ],
        floors: [DashboardFloor(floorId: "ground", name: "Ground")]
    )

    private func entity(_ entityId: String, _ state: String, _ attributes: [String: Any] = [:]) throws -> HAEntity {
        try #require(Fixtures.entity(entityId, state, attributes))
    }

    private func presenter(
        platformIcons: HADashboardValue? = nil,
        wording: DashboardWording = DashboardWording()
    ) -> DashboardEntityPresenter {
        var describer = DashboardEntityDescriber()
        describer.icon = { entity in
            entity.state == "on" ? .lightbulbOnIcon : .lightbulbOutlineIcon
        }
        describer.domainIcon = { domain in
            domain == .light ? .lightbulbIcon : .eyeIcon
        }
        return DashboardEntityPresenter(
            hass: hass,
            strings: DashboardStrings(),
            describer: describer,
            platformIcons: platformIcons,
            wording: wording
        )
    }

    // MARK: - Names

    @Test func theFullNameIsTheDevicesThenTheEntitysOwn() throws {
        let presenter = presenter()
        #expect(presenter.name(entityId: "light.counter", entity: nil) == "Counter Light")
        // The only name there is for a device's main feature.
        #expect(presenter.name(entityId: "switch.plug", entity: nil) == "Plug")
        #expect(presenter.name(entityId: "sensor.plug_power", entity: nil) == "Plug power")
    }

    @Test func anEntityTheRegistryDoesNotKnowIsNamedByItsStateOrItsId() throws {
        let presenter = presenter()
        let named = try entity("light.porch", "on", ["friendly_name": "Porch"])
        #expect(presenter.name(entityId: "light.porch", entity: named) == "Porch")
        #expect(presenter.name(entityId: "light.porch", entity: try entity("light.porch", "on")) == "light.porch")
        #expect(presenter.name(entityId: "light.porch", entity: nil) == "light.porch")
    }

    @Test func aLineOfNamesIsPutTogetherFromTheRegistries() throws {
        let presenter = presenter()
        let line: (String, [HADashboardEntityContentPart]) -> String? = { entityId, parts in
            presenter.text(.parts(parts), defaultParts: [], entityId: entityId, entity: nil)
        }
        #expect(line("light.counter", [.name(.entity)]) == "Light")
        #expect(line("light.counter", [.name(.device), .name(.area), .name(.floor)]) == "Counter · Kitchen · Ground")
        // The device's name is the entity's too: it is said once.
        #expect(line("switch.plug", [.name(.device), .name(.entity)]) == "Plug")
        // Under its device, the name an older integration wrote loses the device's in front.
        #expect(line("sensor.plug_power", [.name(.entity)]) == "Power")
        #expect(line("sensor.hall", [.name(.area), .text("now"), .entityId]) == "Hall · now · sensor.hall")
        // Nothing to say is no line at all.
        #expect(line("sensor.hall", [.name(.floor), .name(.device)]) == nil)
    }

    // MARK: - Lines about the state

    @Test func aLineIsHiddenFixedOrWhatTheCardTypeSaysByDefault() throws {
        let presenter = presenter()
        let light = try entity("light.counter", "on", ["brightness": 128])
        #expect(
            presenter.text(.hidden, defaultParts: [.state(variant: nil)], entityId: "light.counter", entity: light)
                == nil
        )
        #expect(presenter.text(.text("Hello"), defaultParts: [], entityId: "light.counter", entity: light) == "Hello")
        #expect(
            presenter.text(nil, defaultParts: [.name(.area)], entityId: "light.counter", entity: light)
                == "Kitchen"
        )
    }

    @Test func aLineAboutTheStateOfAnEntityThatIsNotThereSaysSo() {
        let presenter = presenter()
        #expect(
            presenter.text(nil, defaultParts: [.state(variant: nil)], entityId: "light.gone", entity: nil)
                == "Entity not found"
        )
    }

    @Test func theStateIsWrittenInTheServersWordsAndTheUsersFormat() throws {
        let presenter = presenter(wording: DashboardWording(
            userData: ["language": "nl", "number_format": "decimal_comma"],
            translations: ["component.light.entity_component._.state.on": "Aan"]
        ))
        let light = try entity("light.counter", "on")
        #expect(presenter.stateText(light) == "Aan")
        #expect(presenter.stateName("on", of: light) == "Aan")
        #expect(presenter.stateName("on", domain: "light") == "Aan")
        #expect(
            presenter.text(nil, defaultParts: [.state(variant: nil)], entityId: "light.counter", entity: light)
                == "Aan"
        )

        let temperature = try entity("sensor.outside", "15.64", ["unit_of_measurement": "°C"])
        // Between a number and its unit is a space a line does not break at.
        #expect(presenter.stateText(temperature) == "15,64\u{00a0}°C")
        #expect(presenter.number(1234.5) == "1.234,5")
        #expect(presenter.format(21.44) == "21,4")
    }

    @Test func anAttributeTheEntityDoesNotHaveIsLeftOutOfALineWithFixedText() throws {
        let presenter = presenter(wording: DashboardWording(
            translations: ["component.light.entity_component._.state.on": "On"]
        ))
        let light = try entity("light.counter", "on", ["brightness": 128])
        let line = presenter.text(
            .parts([.text("Now"), .state(variant: nil), .attribute("effect"), .attribute("brightness")]),
            defaultParts: [],
            entityId: "light.counter",
            entity: light
        )
        #expect(line == "Now · On · 50%")
    }

    @Test func aTileSaysWhatTheFrontendSaysUnderAName() {
        // A light says how bright it is, most others the state they are in.
        #expect(DashboardEntityPresenter.defaultStateParts(forDomain: "light") == [.attribute("brightness")])
        #expect(DashboardEntityPresenter.defaultStateParts(forDomain: "switch") == [.state(variant: nil)])
        #expect(DashboardEntityPresenter.separator == " · ")
    }

    // MARK: - Icons

    @Test func theIconACardAsksForWins() throws {
        let presenter = presenter()
        let light = try entity("light.counter", "on")
        #expect(presenter.icon(entityId: "light.counter", entity: light, override: "mdi:lamp") == .lampIcon)
        // An icon the font does not have is the question mark, not another entity's.
        #expect(
            presenter.icon(entityId: "light.counter", entity: light, override: "mdi:no-such-icon")
                == .helpCircleOutlineIcon
        )
    }

    @Test func anIntegrationsIconForTheStateComesBeforeTheDomains() throws {
        let presenter = presenter(platformIcons: [
            "hue": ["light": ["bulb": ["default": "mdi:lightbulb-group", "state": ["off": "mdi:lightbulb-group-off"]]]],
        ])
        #expect(
            presenter.icon(entityId: "light.counter", entity: try entity("light.counter", "on"))
                == .lightbulbGroupIcon
        )
        #expect(
            presenter.icon(entityId: "light.counter", entity: try entity("light.counter", "off"))
                == .lightbulbGroupOffIcon
        )
        // An icon set on the entity itself is the app's to read, as everywhere else it shows one.
        let own = try entity("light.counter", "on", ["icon": "mdi:lamp"])
        #expect(presenter.icon(entityId: "light.counter", entity: own) == .lightbulbOnIcon)
    }

    @Test func withoutAnIntegrationsIconTheAppSaysWhichIconAnEntityHas() throws {
        let presenter = presenter()
        #expect(
            presenter.icon(entityId: "light.counter", entity: try entity("light.counter", "on"))
                == .lightbulbOnIcon
        )
        #expect(
            presenter.icon(entityId: "light.counter", entity: try entity("light.counter", "off"))
                == .lightbulbOutlineIcon
        )
    }

    @Test func anEntityWithNoStateHasItsRegistryIconOrItsDomains() {
        let presenter = presenter()
        #expect(presenter.icon(entityId: "sensor.hall", entity: nil) == .thermometerIcon)
        #expect(presenter.icon(entityId: "light.gone", entity: nil) == .lightbulbIcon)
        #expect(presenter.icon(entityId: "sensor.gone", entity: nil) == .eyeIcon)
        #expect(presenter.icon(entityId: "nonsense.gone", entity: nil) == .helpCircleOutlineIcon)
    }

    // MARK: - Colours

    @Test func anEntitysColourIsSaidInTheTermsAThemeReads() throws {
        let presenter = presenter()
        // An entity that is not there is drawn at rest.
        #expect(presenter.themedColor(entity: nil) == DashboardEntityColor(isActive: false, fallback: .inactive))

        let red = try entity("light.counter", "on", ["rgb_color": [255, 0, 0]])
        #expect(presenter.themedColor(entity: red, override: "amber") == DashboardEntityColor(
            configuredName: "amber",
            isActive: true,
            lightRGB: [255, 0, 0],
            themeVariables: ["--state-light-on-color", "--state-light-active-color", "--state-active-color"],
            fallback: .icon
        ))

        let off = try entity("light.counter", "off")
        #expect(presenter.themedColor(entity: off) == DashboardEntityColor(
            isActive: false,
            themeVariables: ["--state-light-off-color", "--state-light-inactive-color", "--state-inactive-color"],
            fallback: .inactive
        ))
    }

    @Test func anIconOnARowKeepsTheIconsColourAtRest() throws {
        let presenter = presenter()
        // A tile at rest is grey; the icon beside a name stays as every icon is.
        let off = try entity("remote.tv", "off")
        #expect(presenter.themedBadgeColor(entity: off) == DashboardEntityColor(
            isActive: false,
            themeVariables: ["--state-remote-off-color", "--state-remote-inactive-color"],
            fallback: .icon
        ))
        let on = try entity("light.counter", "on", ["rgb_color": [255, 0, 0]])
        #expect(presenter.themedBadgeColor(entity: on) == presenter.themedColor(entity: on))
    }

    @Test func aGroupStandingInForALightHasTheLightsColour() throws {
        let members = [try entity("light.lamp", "on", ["rgb_color": [255, 0, 0]])]
        let group = try entity("group.lights", "on", ["entity_id": ["light.lamp"]])
        let shown = try #require(GroupRules.entityAsMemberDomain(group, members: members))
        #expect(presenter().themedColor(entity: shown).lightRGB == [255, 0, 0])
        #expect(presenter().themedColor(entity: group).lightRGB == nil)
    }

    @Test func aPersonsColourIsNotTheirTiles() throws {
        let home = try entity("person.bruno", "home")
        // Where they are is said by a badge: the tile itself only has the colour of anything active.
        #expect(presenter().themedColor(entity: home, override: "red") == DashboardEntityColor(
            configuredName: "red",
            isActive: true,
            fallback: .icon
        ))
    }

    @Test func aDomainWithNoColourOfItsOwnHasOnlyTheFallback() throws {
        let sensor = try entity("sensor.outside", "15.6")
        let color = presenter().themedColor(entity: sensor)
        #expect(color.themeVariables.isEmpty)
        #expect(color.lightRGB == nil)
        #expect(color.fallback == (color.isActive ? .icon : .inactive))
    }

    @Test func theVariablesAnEntityFallsBackOnAreTheFrontends() {
        #expect(StateColorVariable.allCases.map(\.rawValue) == [
            "--state-icon-color",
            "--state-inactive-color",
            "--state-unavailable-color",
            "--state-sensor-battery-high-color",
            "--state-sensor-battery-medium-color",
            "--state-sensor-battery-low-color",
        ])
    }

    // MARK: - Activity, units, dates

    @Test func anEntityIsActiveAsTheFrontendDecidesIt() throws {
        let presenter = presenter()
        #expect(presenter.isActive(try entity("light.counter", "on")))
        #expect(!presenter.isActive(try entity("light.counter", "off")))
        #expect(!presenter.isActive(try entity("light.counter", "unavailable")))
        #expect(!presenter.isActive(nil))
    }

    @Test func theServersUnitsAndTimeZoneAreTheOnesWrittenIn() {
        let server = presenter(wording: DashboardWording(
            userData: ["time_zone": "server"],
            timeZone: "Asia/Tokyo",
            unitSystem: ["temperature": "°F"]
        ))
        #expect(server.temperatureUnit == "°F")
        #expect(server.timeZone.identifier == "Asia/Tokyo")
        #expect(presenter().temperatureUnit == "°C")
        #expect(presenter(wording: DashboardWording(userData: ["language": "pt-BR"])).language.identifier == "pt-BR")
    }

    @Test func aChartsAxisIsWrittenByHowMuchTimeItSpans() throws {
        let presenter = presenter(wording: DashboardWording(
            userData: ["language": "en", "time_format": "24", "time_zone": "server"],
            timeZone: "UTC"
        ))
        // 2021-08-10 21:15:24 UTC, a Tuesday.
        let date = Date(timeIntervalSince1970: 1_628_630_124)
        #expect(presenter.axisText(date, spanning: 60) == "21:15:24")
        #expect(presenter.axisText(date, spanning: 3600) == "21:15")
        #expect(presenter.axisText(date, spanning: 3 * 86400) == "Tue")
        #expect(presenter.axisText(date, spanning: 10 * 86400) == "Aug 10")
        #expect(presenter.axisText(date, spanning: 100 * 86400) == "August")
        // Where a day begins, the day is what is written.
        let midnight = Date(timeIntervalSince1970: 1_628_553_600)
        #expect(presenter.axisText(midnight, spanning: 86400) == "Aug 10")
        // Where a day, a month or a year begins is written in bold.
        #expect(presenter.isAxisTextEmphasized(midnight, spanning: 86400))
        #expect(!presenter.isAxisTextEmphasized(date, spanning: 86400))
        #expect(!presenter.isAxisTextEmphasized(midnight, spanning: 3 * 86400))
        let firstOfAugust = Date(timeIntervalSince1970: 1_627_776_000)
        #expect(presenter.isAxisTextEmphasized(firstOfAugust, spanning: 10 * 86400))
        #expect(!presenter.isAxisTextEmphasized(midnight, spanning: 10 * 86400))
        #expect(!presenter.isAxisTextEmphasized(firstOfAugust, spanning: 100 * 86400))
        let newYear = Date(timeIntervalSince1970: 1_609_459_200)
        #expect(presenter.isAxisTextEmphasized(newYear, spanning: 100 * 86400))
        #expect(presenter.timeText(date) == "21:15")
        #expect(presenter.weekdayText(date) == "Tue")
        #expect(presenter.dateText(date) == "August 10, 2021")
    }

    @Test func aKindOfEntityIsCalledWhatTheServerCallsIt() {
        let presenter = presenter(wording: DashboardWording(translations: [
            "component.binary_sensor.entity_component.garage_door.name": "Garagedeur",
        ]))
        #expect(presenter.deviceClassName("garage_door", domain: .binarySensor) == "Garagedeur")
        // Without the server's word for it, the class is spelled out.
        #expect(presenter.deviceClassName("garage_door", domain: .cover) == "Garage door")
        #expect(presenter.domainName(.cover) == "cover")
    }

    @Test func aPrecisionIsShownOnTheReadingItself() {
        let presenter = presenter()
        #expect(presenter.number(15.64, decimals: 0) == "16")
        #expect(presenter.number(15.64, decimals: 1) == "15.6")
        #expect(presenter.number(15.64, decimals: 4) == "15.6400")
    }

    @Test func anIntegrationIsCalledByItsNameSpelledOut() {
        #expect(presenter().integrationName("philips_hue") == "Philips Hue")
        // The server's own title for it comes first.
        let titled = presenter(wording: DashboardWording(translations: ["component.hue.title": "Philips Hue"]))
        #expect(titled.integrationName("hue") == "Philips Hue")
        #expect(titled.domainName(.light) == "light")
        #expect(presenter().integrationName("demo") == "Demo")
    }
}
