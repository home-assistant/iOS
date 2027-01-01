import HADashboardUIKit
import SwiftUI

/// The menu of one integration's entry (`ha-config-entry-row`'s menu), as a button that opens it:
/// reload, rename, copy its id, rename or delete its sub-entries, download its diagnostics, set it
/// up again, its system options, enable or disable it, and delete it, each offered when the
/// frontend offers it and asked about first when the frontend asks.
///
/// Put it in a toolbar or on a row. A page that lists several entries in one menu of its own
/// keeps one ``RegistriesConfigEntryActionsModel`` instead and shows
/// ``RegistriesConfigEntryMenuItems`` for each.
public struct RegistriesConfigEntryMenu<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @ObservedObject private var host: Host
    @StateObject private var model: RegistriesConfigEntryActionsModel
    private let entry: ConfigEntry
    private let onChange: () -> Void

    /// - Parameter onChange: Called after the server changed the entry, or deleted it.
    public init(host: Host, entry: ConfigEntry, onChange: @escaping () -> Void) {
        self.host = host
        self.entry = entry
        self.onChange = onChange
        _model = StateObject(wrappedValue: RegistriesConfigEntryActionsModel(host: host, entryId: entry.entryId))
    }

    public var body: some View {
        Menu {
            RegistriesConfigEntryMenuItems(model: model, entry: entry)
        } label: {
            Label(strings.entries.menu, systemSymbol: .ellipsisCircle)
        }
        .modifier(RegistriesConfigEntryPresentations(host: host, model: model))
        .task(id: entry) {
            model.onChange = onChange
            await model.load()
        }
    }
}

#Preview {
    let host = DashboardRegistriesPreviewHost()
    return NavigationStack {
        Text(verbatim: "Hue Bridge")
            .toolbar {
                RegistriesConfigEntryMenu(
                    host: host,
                    entry: ConfigEntry(entryId: "hue", domain: "hue", title: "Hue Bridge"),
                    onChange: {}
                )
            }
    }
    .environmentObject(host.context)
}
