import HADashboardUIKit
import SwiftUI

/// The form of the entity settings once the entity's entry is read: the warnings over it, the
/// fields of ``RegistriesEntityEditor``, and under them what the frontend's editor has that is
/// not a field (restoring the name and the entity id, the helper's options, voice assistants).
struct RegistriesEntitySettingsForm<Host: DashboardRegistriesHost>: View {
    @Environment(\.haComponentStyle) private var style
    @Environment(\.registriesStrings) private var strings
    @ObservedObject private var host: Host
    @State private var failure: String?
    @State private var isEnabling = false
    /// What the server says of an entity it enabled, shown before the page leaves.
    @State private var notice: String?
    @State private var noticeContinuation: CheckedContinuation<Void, Never>?
    @State private var isShowingVoice = false
    @State private var isShowingHelper = false
    @State private var optionsFlow: DataEntryFlowStart?
    private let input: RegistriesEntityEditorInput
    private let related: HADashboardValue?
    private let onReload: () async -> Void
    private let onDone: () -> Void

    /// - Parameters:
    ///   - related: What `search/related` says the entity is part of, for the delete question.
    ///   - onReload: Reads the entry again, after the entity was enabled from the warning.
    init(
        host: Host,
        input: RegistriesEntityEditorInput,
        related: HADashboardValue? = nil,
        onReload: @escaping () async -> Void = {},
        onDone: @escaping () -> Void = {}
    ) {
        self.host = host
        self.input = input
        self.related = related
        self.onReload = onReload
        self.onDone = onDone
    }

    var body: some View {
        let presenter = host.context.presenter
        RegistriesFormPage(
            host: host,
            title: strings.entities.settings,
            fields: RegistriesEntityEditor.fields(input, strings: strings) { reading, decimals in
                decimals.map { presenter.number(reading, decimals: $0) } ?? presenter.number(reading)
            },
            data: RegistriesEntityEditor.data(of: input),
            labels: RegistriesEntityEditor.labels(input, strings: strings),
            helpers: RegistriesEntityEditor.helpers(input, strings: strings),
            saveTitle: strings.entities.update,
            needsChange: true,
            save: save,
            deletion: deletion,
            onDone: onDone,
            header: header,
            footer: footer
        )
        .alert(
            notice ?? "",
            isPresented: Binding(get: { notice != nil }, set: { if !$0 { acknowledgeNotice() } })
        ) {
            // Leaving the alert is what acknowledges it, once.
            Button(strings.ok, role: .cancel) {}
        }
        .navigationDestination(isPresented: $isShowingVoice) {
            RegistriesEntityVoicePage(host: host, entityId: input.entry.entityId)
        }
        .navigationDestination(isPresented: $isShowingHelper) {
            if let domain = formHelperDomain {
                RegistriesHelperFormPage(host: host, domain: domain, entityId: input.entry.entityId)
                    .environment(\.registriesIsPushed, true)
            }
        }
        .dashboardDataEntryFlow(host: host, start: $optionsFlow)
    }

    /// The kind of helper the entity is, when it is one the frontend edits with a form of its own
    /// (`entity-settings-helper-tab`): an entity of a helper domain, made by that domain.
    private var formHelperDomain: HelperDomain? {
        HelperDomain(rawValue: input.entry.platform).flatMap { $0.rawValue == input.entry.domain ? $0 : nil }
    }

    // MARK: Over the form

    @ViewBuilder
    private func header(_ data: [String: HADashboardValue]) -> some View {
        let words = strings.entities
        if let failure {
            HAAlertView(failure.isEmpty ? strings.unknownError : failure, alertType: .error)
        }
        switch RegistriesEntityEditor.status(input) {
        case .deviceDisabled?:
            HAAlertView(words.deviceDisabled, alertType: .warning)
        case let .disabled(canEnable)?:
            if canEnable {
                HAAlertView(alertType: .warning, narrow: true) {
                    Text(words.entityDisabled)
                } action: {
                    Button(words.enableEntity) {
                        Task { await enable() }
                    }
                    .buttonStyle(.secondaryButton)
                    .disabled(isEnabling)
                }
            } else {
                HAAlertView(words.entityDisabled, alertType: .warning)
            }
        case .unavailable?:
            HAAlertView(words.unavailable, alertType: .warning)
        case nil:
            EmptyView()
        }
        if let areaId = RegistriesEntityEditor.areaLostBySaving(input, data: data) {
            // The frontend asks this when saving; here saving is the answer.
            HAAlertView(
                words.useDeviceAreaConfirmText(host.context.hass.area(areaId)?.name ?? areaId),
                title: words.useDeviceAreaConfirmTitle,
                alertType: .warning
            )
        }
        if RegistriesEntityEditor.isDefaultCodeInvalid(input, data: data) {
            HAAlertView(words.defaultCodeError, alertType: .error)
        }
    }

    // MARK: Under the form

    /// A link of the frontend's, or a row of the system's forms.
    @ViewBuilder
    private func restoreButton(_ title: String, action: @escaping () -> Void) -> some View {
        if style.isPlatform {
            HAFormButton(title, action: action)
        } else {
            Button(title, action: action)
                .buttonStyle(.linkButton)
        }
    }

    @ViewBuilder
    private func footer(_ data: Binding<[String: HADashboardValue]>) -> some View {
        let words = strings.entities
        let originalName = input.entry.originalName ?? ""
        let nameField = RegistriesEntityField.name.rawValue
        let mainEntityField = RegistriesEntityField.mainEntity.rawValue
        let isMainEntity = data.wrappedValue[mainEntityField]?.boolValue == true
        if !isMainEntity, RegistriesFormValues.text(data.wrappedValue[nameField]) != originalName {
            restoreButton(words.restoreName) {
                // `_restoreName`: an entity of a device whose integration gives it no name
                // becomes the device's main entity.
                data.wrappedValue[nameField] = originalName.isEmpty ? nil : .string(originalName)
                if input.hasDevice, originalName.isEmpty {
                    data.wrappedValue[mainEntityField] = .bool(true)
                }
            }
        }
        restoreButton(words.restoreEntityId) {
            Task { await restoreEntityId(data) }
        }
        if let helper = input.helperEntry, helper.supportsOptions, helper.domain != "switch_as_x" {
            let integration = host.context.presenter.integrationName(helper.domain)
            HAListItemNavigation(
                headline: words.configureState(integration),
                supportingText: words.configureStateSecondary(integration)
            ) {
                optionsFlow = .options(entryId: helper.entryId, domain: helper.domain)
            }
        }
        if let domain = formHelperDomain {
            // The frontend's helper tab: the helper's own options, in its form.
            let kind = strings.helpers.typeName(domain)
            HAListItemNavigation(
                headline: words.configureState(kind),
                supportingText: words.configureStateSecondary(kind)
            ) {
                isShowingHelper = true
            }
        }
        HAListItemNavigation(
            headline: words.voiceAssistants,
            supportingText: input.entry.namedAliases.isEmpty
                ? words.noAliases
                : input.entry.namedAliases.joined(separator: ", ")
        ) {
            isShowingVoice = true
        }
    }

    /// The delete button, for an entity the frontend lets go of.
    private var deletion: RegistriesDeletion? {
        guard RegistriesEntityEditor.canDelete(input) else {
            return nil
        }
        let name = input.entry.entryName ?? input.deviceName.flatMap { $0.isEmpty ? nil : $0 }
            ?? strings.entities.unnamedEntity
        return RegistriesDeletion(
            button: strings.entities.delete,
            title: strings.entities.confirmDeleteTitle,
            text: RegistriesEntityEditor.deleteText(name: name, related: related, strings: strings.entities),
            confirm: strings.delete,
            run: { await host.registriesError(RegistriesEntityEditor.deleteRequest(input)) }
        )
    }

    // MARK: Changes

    /// Saves the form, then says what enabling an entity takes before the page leaves.
    private func save(_ data: [String: HADashboardValue]) async -> String? {
        switch await host.registries(RegistriesEntityEditor.request(input, data: data)) {
        case let .failure(error):
            return error.message ?? ""
        case let .success(value):
            await show(RegistriesEntityUpdateResult(value: value).notices(strings.entities))
            return nil
        }
    }

    /// The warning's Enable button (`_enableEntry`).
    private func enable() async {
        isEnabling = true
        defer { isEnabling = false }
        failure = nil
        switch await host.registries(RegistriesEntityEditor.enableRequest(input)) {
        case let .failure(error):
            failure = error.message ?? ""
        case let .success(value):
            await show(RegistriesEntityUpdateResult(value: value).notices(strings.entities))
            await onReload()
        }
    }

    /// Shows each notice in an alert, and waits for it to be read.
    private func show(_ notices: [String]) async {
        for text in notices {
            await withCheckedContinuation { continuation in
                noticeContinuation = continuation
                notice = text
            }
        }
    }

    private func acknowledgeNotice() {
        notice = nil
        noticeContinuation?.resume()
        noticeContinuation = nil
    }

    /// Puts back the id the server would give the entity today (`_restoreEntityId`).
    private func restoreEntityId(_ data: Binding<[String: HADashboardValue]>) async {
        guard case let .success(answer) = await host.registries(
            .automaticEntityIds(entityIds: [input.entry.entityId])
        ) else {
            return
        }
        let objectId = RegistriesEntityEditor.automaticObjectId(input, answer: answer) ?? input.entry.objectId
        data.wrappedValue[RegistriesEntityField.entityId.rawValue] = .string(objectId)
    }
}

#Preview {
    NavigationStack {
        RegistriesEntitySettingsForm(
            host: DashboardRegistriesPreviewHost(),
            input: RegistriesPreviewFixtures.entityInput("lock.front_door")
        )
    }
}
