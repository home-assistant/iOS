import HADashboardUIKit
import SwiftUI

/// The settings of an entity in full, as the frontend's `entity-registry-settings`: its name,
/// icon, type, unit, precision, default code, entity id, area, labels, whether it is enabled and
/// shown, and the way to its voice assistant settings. It reads the entity's entry, then shows
/// ``RegistriesEntitySettingsForm``. An entity without an entry says why it has no settings.
///
/// Pushed on a stack or shown in a sheet's: saving or deleting leaves, and `onDone` is told.
public struct RegistriesEntitySettingsPage<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @ObservedObject private var host: Host
    @State private var input: RegistriesEntityEditorInput?
    @State private var related: HADashboardValue?
    @State private var isLoading = true
    /// Counts the times the entry was read, so the form starts over from what the server has.
    @State private var version = 0
    private let entityId: String
    private let onDone: () -> Void

    public init(host: Host, entityId: String, onDone: @escaping () -> Void = {}) {
        self.host = host
        self.entityId = entityId
        self.onDone = onDone
    }

    public var body: some View {
        Group {
            if let input {
                RegistriesEntitySettingsForm(
                    host: host,
                    input: input,
                    related: related,
                    onReload: { await load() },
                    onDone: onDone
                )
                .id(version)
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
        .navigationTitle(strings.entities.settings)
        .navigationBarTitleDisplayMode(.inline)
        .task(id: entityId) {
            await load()
        }
    }

    private func load() async {
        if let entry = await RegistriesEntityReader.entry(of: entityId, from: host) {
            related = await host.context.loadRelatedItems(entry.entityId)
            input = await RegistriesEntityReader.input(for: entry, from: host)
            version += 1
        }
        isLoading = false
    }
}

#Preview {
    NavigationStack {
        RegistriesEntitySettingsPage(host: DashboardRegistriesPreviewHost(), entityId: "lock.front_door")
    }
}
