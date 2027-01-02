import HADashboardUIKit
import SwiftUI

/// The zone editor (`dialog-zone-detail`) and the editor of Home Assistant's own location
/// (`dialog-home-zone-detail`): the zone on a map, drawn from the latitude, longitude and radius
/// under it as they are typed, and for a zone its name, icon and whether it is passive, with the
/// button that deletes it after asking.
struct RegistriesZoneEditorPage<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @ObservedObject var host: Host
    let target: RegistriesZoneTarget
    /// Where Home Assistant is: where a new zone starts.
    let home: (latitude: Double, longitude: Double)
    var onDone: () -> Void = {}

    var body: some View {
        switch target {
        case .new:
            zoneEditor(nil, at: home)
        case let .newAt(latitude, longitude):
            zoneEditor(nil, at: (latitude, longitude))
        case let .zone(zone):
            zoneEditor(zone, at: home)
        case let .home(name, data):
            RegistriesFormPage(
                host: host,
                title: strings.editItem(name),
                fields: RegistriesZoneEditor.locationFields,
                data: data,
                labels: RegistriesZoneEditor.labels(strings),
                saveTitle: strings.save,
                needsChange: true,
                save: { await host.registriesError(RegistriesZoneEditor.homeRequest($0)) },
                onDone: onDone,
                header: { data in
                    RegistriesZoneMap(name: name, icon: "mdi:home", data: data)
                }
            )
        }
    }

    /// - Parameter place: Where a new zone starts.
    private func zoneEditor(_ zone: ConfigZone?, at place: (latitude: Double, longitude: Double)) -> some View {
        RegistriesFormPage(
            host: host,
            title: zone.map { strings.editItem($0.name) } ?? strings.zoneNew,
            fields: RegistriesZoneEditor.fields,
            data: RegistriesZoneEditor.data(of: zone, home: place),
            labels: RegistriesZoneEditor.labels(strings),
            helpers: RegistriesZoneEditor.helpers(strings),
            saveTitle: zone == nil ? strings.create : strings.save,
            isNew: zone == nil,
            needsChange: true,
            validate: { RegistriesZoneEditor.problem($0, strings: strings) },
            save: { await host.registriesError(RegistriesZoneEditor.request($0, zoneId: zone?.id)) },
            deletion: zone.map { zone in
                RegistriesDeletion(
                    button: strings.delete,
                    title: strings.zoneDeleteText,
                    confirm: strings.delete,
                    run: { await host.registriesError(.deleteZone(zoneId: zone.id)) }
                )
            },
            onDone: onDone,
            header: { data in
                RegistriesZoneMap(name: data["name"]?.stringValue ?? "", icon: data["icon"]?.stringValue, data: data)
            }
        )
    }
}

#Preview {
    NavigationStack {
        RegistriesZoneEditorPage(host: DashboardRegistriesPreviewHost(), target: .new, home: (52.37, 4.89))
    }
}
