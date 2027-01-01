import HADashboardUIKit
import SwiftUI

/// The people page of Home Assistant's settings (`ha-config-person`) with its person dialog
/// (`dialog-person-detail`): the people set up in the interface, each opening its editor, those
/// of YAML, which cannot be changed, and the bar's plus for a new person. The editor deletes
/// after asking. Whether a person can log in is changed on the users page.
public struct RegistriesPeoplePage<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @ObservedObject private var host: Host
    @State private var editing: RegistriesEditorTarget<ConfigPerson>?
    @State private var reloadToken = 0
    @State private var opensPersonId: String?

    /// - Parameter personId: A person whose editor is open once the people are read, as
    ///   `/config/person/edit/<id>` asks.
    public init(host: Host, personId: String? = nil) {
        self.host = host
        _opensPersonId = State(initialValue: personId)
    }

    public var body: some View {
        RegistriesListPage(
            title: strings.peopleTitle,
            reloadToken: reloadToken,
            load: {
                let people = await host.config(.persons, ConfigPerson.list(from:))
                open(in: people)
                return people
            },
            content: { people in
                let storage = people.filter { !$0.isFromYAML }
                let yaml = people.filter(\.isFromYAML)
                Section {
                    if storage.isEmpty {
                        DashboardConfigEmptyRow(text: strings.peopleNone)
                    }
                    ForEach(storage) { person in
                        Button {
                            editing = .existing(id: person.id, person)
                        } label: {
                            DashboardPersonRow(person: person)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                if !yaml.isEmpty {
                    Section {
                        ForEach(yaml) { person in
                            DashboardPersonRow(person: person)
                        }
                    } footer: {
                        Text(strings.peopleYAMLNote)
                    }
                }
            }
        )
        .toolbar {
            RegistriesAddButton(title: strings.personAdd) { editing = .new }
        }
        .registriesSheet(host: host, item: $editing) { target in
            RegistriesPersonEditorPage(host: host, person: target.item, onDone: { reloadToken += 1 })
        }
        .environmentObject(host.context)
    }

    /// Opens the editor the address asked for, once.
    private func open(in people: [ConfigPerson]?) {
        guard let personId = opensPersonId, let people else {
            return
        }
        opensPersonId = nil
        if let person = people.first(where: { $0.id == personId && !$0.isFromYAML }) {
            editing = .existing(id: person.id, person)
        }
    }
}

#Preview {
    NavigationStack {
        RegistriesPeoplePage(host: DashboardRegistriesPreviewHost())
    }
}
