import HADashboardUIKit
import SwiftUI

/// The person editor (`dialog-person-detail`): a new person, or one that exists with the button that deletes
/// them after asking.
struct RegistriesPersonEditorPage<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @ObservedObject var host: Host
    /// What is changed, `nil` for something new.
    let person: ConfigPerson?
    var onDone: () -> Void = {}

    var body: some View {
        RegistriesFormPage(
            host: host,
            title: person.map { strings.editItem($0.name) } ?? strings.personAdd,
            fields: RegistriesPersonEditor.fields,
            data: RegistriesPersonEditor.data(of: person),
            labels: RegistriesPersonEditor.labels(strings),
            helpers: RegistriesPersonEditor.helpers(strings),
            saveTitle: person == nil ? strings.create : strings.update,
            isNew: person == nil,
            needsChange: person != nil,
            save: { await host.registriesError(RegistriesPersonEditor.request($0, person: person)) },
            deletion: person.map { person in
                RegistriesDeletion(
                    button: strings.delete,
                    title: strings.personDeleteTitle(person.name),
                    text: strings.personDeleteText,
                    confirm: strings.delete,
                    run: { await host.registriesError(.deletePerson(personId: person.id)) }
                )
            },
            onDone: onDone,
            inset: RegistriesPictureField.inset(
                host: host,
                after: RegistriesPersonEditor.pictureFollows,
                crop: .person
            )
        )
    }
}

#Preview {
    NavigationStack {
        RegistriesPersonEditorPage(host: DashboardRegistriesPreviewHost(), person: nil)
    }
}
