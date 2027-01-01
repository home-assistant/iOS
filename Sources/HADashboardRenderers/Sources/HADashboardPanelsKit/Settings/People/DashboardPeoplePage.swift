import HADashboardUIKit
import SwiftUI

/// The people page of Home Assistant's settings (`ha-config-person`), drawn the way the app's
/// settings are: the people set up in the interface, then those of YAML, which it cannot change.
/// Adding and changing people is the person dialog's work, which has no native version.
public struct DashboardPeoplePage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @ObservedObject private var host: Host

    public init(host: Host) {
        self.host = host
    }

    public var body: some View {
        DashboardConfigListPage(
            host: host,
            title: strings.config.peopleTitle,
            request: .persons,
            read: ConfigPerson.list(from:)
        ) { people in
            let storage = people.filter { !$0.isFromYAML }
            let yaml = people.filter(\.isFromYAML)
            Section {
                if storage.isEmpty {
                    DashboardConfigEmptyRow(text: strings.config.peopleNone)
                }
                ForEach(storage) { person in
                    DashboardPersonRow(person: person)
                }
            }
            if !yaml.isEmpty {
                Section {
                    ForEach(yaml) { person in
                        DashboardPersonRow(person: person)
                    }
                } footer: {
                    Text(strings.config.peopleConfiguredInYAML)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        DashboardPeoplePage(host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context))
    }
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
