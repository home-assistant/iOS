import HADashboardUIKit
import SwiftUI

/// Reads what the entity settings show: the entity's entry in full, and what the form reads
/// around it.
@MainActor
enum RegistriesEntityReader {
    /// The entity's entry in the registry, `nil` for an entity that has none (one without a
    /// unique id) or when the server could not be asked.
    static func entry(of entityId: String, from host: some DashboardRegistriesHost) async -> RegistriesEntityEntry? {
        guard case let .success(value) = await host.registries(.entity(entityId: entityId)) else {
            return nil
        }
        return RegistriesEntityEntry(value: value)
    }

    /// What the form reads besides the entry: the entity's state, its device, the units what it
    /// measures converts to, and the helper it is.
    static func input(
        for entry: RegistriesEntityEntry,
        from host: some DashboardRegistriesHost
    ) async -> RegistriesEntityEditorInput {
        let context = host.context
        let entity = context.states.entity(entry.entityId)
        var input = RegistriesEntityEditorInput(
            entry: entry,
            state: entity?.state,
            attributes: entity.flatMap { HADashboardValue(any: $0.attributes.dictionary).objectValue } ?? [:]
        )
        if let deviceId = entry.deviceId {
            var devices: [ConfigDevice] = []
            if case let .success(value) = await host.config(.devices) {
                devices = ConfigDevice.list(from: value)
            }
            if let device = devices.first(where: { $0.id == deviceId }) {
                input.deviceName = device.displayName ?? ""
                input.isDeviceDisabled = device.disabledBy != nil
                input.deviceAreaName = context.hass.area(device.areaId)?.name
            } else if let device = context.hass.devices[deviceId] {
                input.deviceName = device.displayName ?? ""
                input.deviceAreaName = context.hass.area(context.hass.areaId(of: device))?.name
            }
        }
        if let domain = Domain(entityId: entry.entityId), domain == .sensor || domain == .number,
           let deviceClass = input.effectiveDeviceClass {
            input.convertibleUnits = await context.loadConvertibleUnits(domain, deviceClass)
        }
        if let entryId = entry.configEntryId {
            input.helperEntry = await helperEntry(entryId, from: host)
        }
        return input
    }

    /// The entry an entity belongs to, when its integration is a helper (`_fetchHelperConfigEntry`).
    private static func helperEntry(_ entryId: String, from host: some DashboardRegistriesHost) async -> ConfigEntry? {
        guard case let .success(value) = await host.registries(.configEntry(entryId: entryId)),
              let entry = value["config_entry"].flatMap(ConfigEntry.init(value:)),
              case let .success(manifest) = await host.registries(.manifest(integration: entry.domain)),
              manifest["integration_type"]?.stringValue == "helper" else {
            return nil
        }
        return entry
    }
}
