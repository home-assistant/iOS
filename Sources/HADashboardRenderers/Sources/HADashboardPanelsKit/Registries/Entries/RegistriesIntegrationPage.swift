import HADashboardUIKit
import SwiftUI

/// An integration's page (`ha-config-integration-page`) with the menu of each of its entries
/// (`ha-config-entry-row`): the page the settings already draw, and a menu in the bar that lists
/// the entries, each with what can be done with it. The page is read again after a change.
public struct RegistriesIntegrationPage<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @ObservedObject private var host: Host
    @StateObject private var model: RegistriesConfigEntryActionsModel
    private let domain: String
    /// Goes up after each change, which draws the wrapped page again.
    @State private var version = 0

    public init(host: Host, domain: String) {
        self.host = host
        self.domain = domain
        _model = StateObject(
            wrappedValue: RegistriesConfigEntryActionsModel(host: host, keeping: { $0.domain == domain })
        )
    }

    /// The entries in the page's order: those that need attention first, then by title.
    private var entries: [ConfigEntry] {
        model.details.values.map(\.entry).sorted { lhs, rhs in
            if lhs.state.isError != rhs.state.isError {
                return lhs.state.isError
            }
            return lhs.title.localizedStandardCompare(rhs.title) == .orderedAscending
        }
    }

    public var body: some View {
        let entries = entries
        DashboardIntegrationPage(host: host, domain: domain)
            .id(version)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    if !entries.isEmpty {
                        Menu {
                            if let entry = entries.first, entries.count == 1 {
                                RegistriesConfigEntryMenuItems(model: model, entry: entry)
                            } else {
                                ForEach(entries) { entry in
                                    Menu(entry.title) {
                                        RegistriesConfigEntryMenuItems(model: model, entry: entry)
                                    }
                                }
                            }
                        } label: {
                            Label(strings.entries.menu, systemSymbol: .ellipsisCircle)
                        }
                    }
                }
            }
            .modifier(RegistriesConfigEntryPresentations(host: host, model: model))
            .task(id: domain) {
                model.onChange = { version += 1 }
                await model.load()
            }
    }
}

#Preview {
    let host = DashboardRegistriesPreviewHost()
    return NavigationStack {
        RegistriesIntegrationPage(host: host, domain: "hue")
    }
    .environmentObject(host.context)
}
