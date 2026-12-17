import Foundation
import HAEntityDisplay

extension EntityDisplayFormatter {
    /// The server's English translations for the entities the tests display, as
    /// `frontend/get_translations` returns them.
    static let englishTranslations: [String: String] = [
        "component.binary_sensor.entity_component.motion.state.on": "Detected",
        "component.binary_sensor.entity_component.motion.state.off": "Clear",
        "component.demo.entity.select.speed.state.ridiculous_speed": "Ridiculous speed",
        "component.cover.entity_component._.state.open": "Open",
        "component.cover.entity_component._.state.closed": "Closed",
        "component.climate.entity_component._.state.heat": "Heat",
        "component.climate.entity_component._.state.off": "Off",
        "component.fan.entity_component._.state.on": "On",
        "component.fan.entity_component._.state.off": "Off",
        "component.humidifier.entity_component._.state.on": "On",
        "component.light.entity_component._.state.on": "On",
        "component.light.entity_component._.state.off": "Off",
        "component.valve.entity_component._.state.open": "Open",
        "component.valve.entity_component._.state.closed": "Closed",
        "component.timer.entity_component._.state.idle": "Idle",
        "component.timer.entity_component._.state.active": "Active",
        "component.timer.entity_component._.state.paused": "Paused",
        "component.update.entity_component._.state.on": "Update available",
        "component.update.entity_component._.state.off": "Up-to-date",
    ]

    /// An English user with every preference left at "follow my language", on a metric server, on
    /// a device in UTC whose clock reads `now`.
    static func english(
        now: Date = TestFixtures.date(iso: "2026-12-16T12:00:00+00:00"),
        entities: [String: EntityRegistryDisplayEntry] = [:],
        entityName: @escaping (DisplayEntity, EntityNameType) -> String? = { _, _ in nil }
    ) -> EntityDisplayFormatter {
        EntityDisplayFormatter(
            locale: FrontendLocale(language: "en"),
            config: TestFixtures.demoConfig,
            localization: TestFixtures.localize(englishTranslations),
            entities: { entities[$0] },
            entityName: entityName,
            host: .test(now: now)
        )
    }
}
