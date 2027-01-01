import HADashboardUIKit
import SwiftUI

/// The label editor (`dialog-label-detail`): a new label, or one that exists with the button that deletes it
/// after asking.
struct RegistriesLabelEditorPage<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @ObservedObject var host: Host
    /// What is changed, `nil` for something new.
    let label: ConfigLabel?
    var onDone: () -> Void = {}

    var body: some View {
        RegistriesFormPage(
            host: host,
            title: label.map { strings.editItem($0.name) } ?? strings.labelNew,
            fields: RegistriesLabelEditor.fields(strings),
            data: RegistriesLabelEditor.data(of: label),
            labels: RegistriesLabelEditor.labels(strings),
            saveTitle: label == nil ? strings.create : strings.update,
            isNew: label == nil,
            needsChange: label != nil,
            save: { await host.registriesError(RegistriesLabelEditor.request($0, labelId: label?.labelId)) },
            deletion: label.map { label in
                RegistriesDeletion(
                    button: strings.delete,
                    title: strings.labelDeleteTitle,
                    text: strings.labelDeleteText(label.name),
                    confirm: strings.delete,
                    run: { await host.registriesError(.deleteLabel(labelId: label.labelId)) }
                )
            },
            onDone: onDone
        )
    }
}

#Preview {
    NavigationStack {
        RegistriesLabelEditorPage(host: DashboardRegistriesPreviewHost(), label: nil)
    }
}
