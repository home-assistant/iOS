import HADashboardUIKit
import SwiftUI

/// The labels of an entity on their own: the picker of the entity settings (`ha-labels-picker`),
/// saved as the entry's `labels`. What the entity details' labels field opens.
///
/// Pushed on a stack or shown in a sheet's: saving leaves, and `onDone` is told.
public struct RegistriesEntityLabelsPage<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @ObservedObject private var host: Host
    @State private var entry: RegistriesEntityEntry?
    @State private var isLoading = true
    private let entityId: String
    private let onDone: () -> Void

    public init(host: Host, entityId: String, onDone: @escaping () -> Void = {}) {
        self.host = host
        self.entityId = entityId
        self.onDone = onDone
    }

    public var body: some View {
        Group {
            if let entry {
                RegistriesFormPage(
                    host: host,
                    title: strings.labels,
                    fields: RegistriesEntityEditor.labelsFields,
                    data: RegistriesEntityEditor.labelsData(of: entry),
                    labels: [RegistriesEntityField.labels.rawValue: strings.labels],
                    saveTitle: strings.save,
                    needsChange: true,
                    save: { data in
                        await host.registriesError(
                            RegistriesEntityEditor.labelsRequest(entityId: entry.entityId, data: data)
                        )
                    },
                    onDone: onDone
                )
            } else if isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    HAAlertView(strings.entities.noUniqueId(entityId, strings.entities.faq), alertType: .warning)
                        .padding(DesignSystem.Spaces.two)
                }
            }
        }
        .navigationTitle(strings.labels)
        .navigationBarTitleDisplayMode(.inline)
        .task(id: entityId) {
            entry = await RegistriesEntityReader.entry(of: entityId, from: host)
            isLoading = false
        }
    }
}

#Preview {
    NavigationStack {
        RegistriesEntityLabelsPage(host: DashboardRegistriesPreviewHost(), entityId: "lock.front_door")
    }
}
