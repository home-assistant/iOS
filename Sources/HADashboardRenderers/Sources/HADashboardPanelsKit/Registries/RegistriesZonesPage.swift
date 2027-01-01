import HADashboardUIKit
import SwiftUI

/// The zones page of Home Assistant's settings (`ha-config-zone`) with its zone dialogs
/// (`dialog-zone-detail`, `dialog-home-zone-detail`): Home Assistant's own location, which opens
/// its editor unless YAML sets it, the zones set up in the interface, each opening its editor,
/// those of YAML, and the bar's plus for a new zone. The editor draws the zone on a map from its
/// latitude, longitude and radius, and deletes after asking.
public struct RegistriesZonesPage<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @ObservedObject private var host: Host
    @State private var editing: RegistriesZoneTarget?
    @State private var reloadToken = 0
    @State private var opening: RegistriesZoneOpening?
    @State private var cannotEdit = false
    @State private var core: HADashboardValue = .null

    /// What the page reads: the zones, and how the server itself is set up.
    private struct Loaded {
        let zones: [ConfigZone]
        let core: HADashboardValue
    }

    /// - Parameter opening: The editor that is open once the zones are read.
    public init(host: Host, opening: RegistriesZoneOpening? = nil) {
        self.host = host
        _opening = State(initialValue: opening)
    }

    public var body: some View {
        RegistriesListPage(
            title: strings.zonesTitle,
            reloadToken: reloadToken,
            load: { await load() },
            content: { loaded in
                rows(loaded)
            }
        )
        .toolbar {
            RegistriesAddButton(title: strings.zoneCreate) { editing = .new }
        }
        .registriesSheet(host: host, item: $editing) { target in
            RegistriesZoneEditorPage(
                host: host,
                target: target,
                home: (core["latitude"]?.doubleValue ?? 0, core["longitude"]?.doubleValue ?? 0),
                onDone: { reloadToken += 1 }
            )
        }
        .alert(strings.zoneCannotEdit, isPresented: $cannotEdit) {
            Button(strings.ok, role: .cancel) {}
        } message: {
            Text(strings.zonesYAMLNote)
        }
    }

    @ViewBuilder
    private func rows(_ loaded: Loaded) -> some View {
        let context = host.context
        let stored = Set(loaded.zones.map { "zone.\($0.id)" })
        let yaml = context.hass.entityIds
            .filter { Domain(entityId: $0) == .zone && $0 != "zone.home" && !stored.contains($0) }
        Section {
            let name = homeName(loaded.core)
            if canEditHome(loaded.core) {
                RegistriesRowButton(
                    title: name,
                    lines: [strings.zoneHomeLocation],
                    action: { editing = homeTarget(loaded.core) },
                    icon: { DashboardConfigIcon(icon: .homeIcon) }
                )
            } else {
                DashboardConfigRow(title: name, lines: [strings.zoneHomeLocation]) {
                    DashboardConfigIcon(icon: .homeIcon)
                }
            }
        }
        Section {
            if loaded.zones.isEmpty {
                DashboardConfigEmptyRow(text: strings.zonesNone)
            }
            ForEach(loaded.zones) { zone in
                RegistriesRowButton(
                    title: zone.name,
                    lines: [zone.radius.map(radiusText)].compactMap { $0 },
                    isDimmed: zone.isPassive,
                    action: { editing = .zone(zone) },
                    icon: { DashboardConfigIcon(named: zone.icon, fallback: .mapMarkerRadiusIcon) }
                )
            }
        }
        if !yaml.isEmpty {
            Section {
                ForEach(yaml, id: \.self) { entityId in
                    DashboardConfigRow(title: context.entityName(entityId)) {
                        DashboardConfigIcon(
                            icon: context.presenter.icon(entityId: entityId, entity: context.states.entity(entityId))
                        )
                    }
                }
            } footer: {
                Text(strings.zonesYAMLNote)
            }
        }
    }

    private func radiusText(_ radius: Double) -> String {
        Measurement(value: radius, unit: UnitLength.meters)
            .formatted(.measurement(width: .abbreviated, usage: .asProvided))
    }

    private func homeName(_ core: HADashboardValue) -> String {
        core["location_name"]?.stringValue ?? host.context.entityName("zone.home")
    }

    /// Home Assistant's own location is changed here unless YAML sets it (`config_source`).
    private func canEditHome(_ core: HADashboardValue) -> Bool {
        ["storage", "default"].contains(core["config_source"]?.stringValue ?? "")
    }

    private func homeTarget(_ core: HADashboardValue) -> RegistriesZoneTarget {
        .home(name: homeName(core), data: [
            "latitude": core["latitude"] ?? 0,
            "longitude": core["longitude"] ?? 0,
            "radius": core["radius"] ?? .number(RegistriesZoneEditor.defaultRadius),
        ])
    }

    private func load() async -> Loaded? {
        guard let zones = await host.config(.zones, ConfigZone.list(from:)),
              case let .success(core) = await host.system(.coreConfiguration) else {
            return nil
        }
        let loaded = Loaded(zones: zones, core: core)
        self.core = core
        open(in: loaded)
        return loaded
    }

    /// Opens the editor the address asked for, once: a zone by its entity, whose id ends with the
    /// zone's own unless the entity was renamed.
    private func open(in loaded: Loaded) {
        guard let opening else {
            return
        }
        self.opening = nil
        switch opening {
        case .new:
            editing = .new
        case let .newAt(latitude, longitude):
            editing = .newAt(latitude: latitude, longitude: longitude)
        case .zone(entityId: "zone.home"):
            if canEditHome(loaded.core) {
                editing = homeTarget(loaded.core)
            } else {
                cannotEdit = true
            }
        case let .zone(entityId):
            if let zone = loaded.zones.first(where: { entityId == "zone.\($0.id)" }) {
                editing = .zone(zone)
            } else {
                cannotEdit = true
            }
        }
    }
}

#Preview {
    NavigationStack {
        RegistriesZonesPage(host: DashboardRegistriesPreviewHost())
    }
}
