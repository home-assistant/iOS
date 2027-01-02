import HADashboardUIKit
import SwiftUI

/// An entity's settings for voice assistants, as the frontend's `entity-voice-settings`: a switch
/// that exposes it to every assistant the server has or takes it back from all, one switch per
/// assistant while it is exposed, and its aliases with its own name as the first of them.
///
/// Every change is sent as it is made, as the frontend sends it, and `onDone` is told of each
/// the server took.
public struct RegistriesEntityVoicePage<Host: DashboardRegistriesHost>: View {
    @Environment(\.haComponentStyle) private var style
    @Environment(\.registriesStrings) private var strings
    @ObservedObject private var host: Host
    @State private var settings: RegistriesEntityVoiceSettings?
    @State private var failure: String?
    @State private var isSending = false
    private let entityId: String
    private let onDone: () -> Void

    public init(host: Host, entityId: String, onDone: @escaping () -> Void = {}) {
        self.host = host
        self.entityId = entityId
        self.onDone = onDone
    }

    public var body: some View {
        Group {
            if let settings {
                HAFormPage(spacing: DesignSystem.Spaces.one) {
                    content(settings)
                }
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle(strings.entities.voiceAssistants)
        .navigationBarTitleDisplayMode(.inline)
        .task(id: entityId) {
            await load()
        }
    }

    /// What the names under it are for: the section's header, which the system draws small and gray.
    @ViewBuilder
    private func aliasesHeader(_ settings: RegistriesEntityVoiceSettings) -> some View {
        let words = strings.entities
        if style.isPlatform {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                Text(words.aliasesHeader)
                Text(settings.aliasesDescription(words))
                    .font(.footnote)
                    .fontWeight(.regular)
            }
        } else {
            Text(words.aliasesHeader)
                .haFont(.headline)
                .padding(.top, DesignSystem.Spaces.one)
            Text(settings.aliasesDescription(words))
                .haFont(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private func content(_ settings: RegistriesEntityVoiceSettings) -> some View {
        let words = strings.entities
        return Group {
            if let failure {
                HAAlertView(failure.isEmpty ? strings.unknownError : failure, alertType: .error)
            }
            Section {
                HAListItemSwitch(
                    headline: words.exposeHeader,
                    isOn: Binding(
                        get: { settings.isExposed },
                        set: { isExposed in change { $0.exposeAll(isExposed) } }
                    )
                )
                if settings.isExposed {
                    ForEach(settings.assistants, id: \.self) { assistant in
                        HAListItemSwitch(
                            headline: words.assistantName(assistant),
                            isOn: Binding(
                                get: { settings.isExposed(to: assistant) },
                                set: { isExposed in change { $0.expose(to: assistant, isExposed) } }
                            )
                        )
                    }
                }
            }
            Section {
                if settings.aliases == nil {
                    HAAlertView(words.aliasesNoUniqueId(words.faq), alertType: .warning)
                } else {
                    HAListItemSwitch(
                        headline: host.context.presenter.name(
                            entityId: entityId,
                            entity: host.context.states.entity(entityId)
                        ),
                        supportingText: words.entityNameAliasDescription,
                        isOn: Binding(
                            get: { settings.hasNameAlias },
                            set: { isUsed in change { $0.setNameAlias(isUsed) } }
                        )
                    )
                    HAMultiPickerField(
                        label: words.aliasLabel,
                        values: settings.names,
                        items: [],
                        helper: settings.names.isEmpty ? words.aliasesNone : nil,
                        allowsCustomValue: true,
                        onChange: { names in change { $0.setNames(names) } }
                    )
                }
            } header: {
                aliasesHeader(settings)
            }
        }
        .disabled(isSending)
    }

    private func load() async {
        let entry = await RegistriesEntityReader.entry(of: entityId, from: host)
        var exposed = ExposedEntities()
        if case let .success(value) = await host.system(.exposedEntities) {
            exposed = ExposedEntities(value: value)
        }
        settings = RegistriesEntityVoiceSettings(entityId: entityId, entry: entry, exposedEntities: exposed)
    }

    /// Makes a change to the settings and sends what it asks of the server. What the server
    /// refuses is said, and the settings are read again.
    private func change(_ apply: (inout RegistriesEntityVoiceSettings) -> RegistriesServerRequest) {
        guard var changed = settings else {
            return
        }
        let request = apply(&changed)
        settings = changed
        failure = nil
        isSending = true
        Task {
            if let error = await host.registriesError(request) {
                failure = error
                await load()
            } else {
                onDone()
            }
            isSending = false
        }
    }
}

#Preview {
    NavigationStack {
        RegistriesEntityVoicePage(host: DashboardRegistriesPreviewHost(), entityId: "light.ceiling")
    }
}
