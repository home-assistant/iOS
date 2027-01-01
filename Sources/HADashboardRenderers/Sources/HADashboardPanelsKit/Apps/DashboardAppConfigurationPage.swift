import HADashboardUIKit
import SFSafeSymbols
import SwiftUI

/// An app's configuration (`supervisor-app-config-tab`): its own options as the form its schema
/// describes or as text, the ports it is reached at, and its audio devices, each saved on its own.
public struct DashboardAppConfigurationPage<Host: DashboardAppsHost>: View {
    @Environment(\.dashboardAppsStrings) private var strings
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @StateObject private var model: DashboardAppConfigurationModel<Host>
    @ObservedObject private var host: Host
    @State private var confirmation: IntegrationConfirmation?

    public init(host: Host, slug: String) {
        self.host = host
        _model = StateObject(wrappedValue: DashboardAppConfigurationModel(host: host, slug: slug))
    }

    public var body: some View {
        Group {
            switch model.app {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            case let .loaded(app):
                content(app)
            }
        }
        .navigationTitle(strings.panelConfiguration)
        .navigationBarTitleDisplayMode(.inline)
        .integrationConfirmation($confirmation)
        .appNotice($model.notice) {}
        .alert(
            strings.dashboardRestartDialogTitle(model.app.value?.name ?? ""),
            isPresented: $model.isSuggestingRestart
        ) {
            Button(strings.dashboardRestartDialogRestart) {
                Task {
                    await model.restart(strings: strings)
                }
            }
            Button(panelStrings.cancelLabel, role: .cancel) {}
        } message: {
            Text(strings.dashboardRestartDialogText)
        }
        .task {
            await model.load(strings: strings)
        }
    }

    @ViewBuilder
    private func content(_ app: SupervisorApp) -> some View {
        if app.hasOptions || app.network != nil || app.hasAudio {
            IntegrationPageScroll {
                if app.isSystemManaged {
                    HAAlertView(title: strings.dashboardSystemManagedTitle, alertType: .warning, narrow: true) {
                        Text(strings.dashboardSystemManagedDescription)
                    } action: {
                        if !model.isControlEnabled {
                            Button(strings.dashboardSystemManagedTakeControl) {
                                model.isControlEnabled = true
                            }
                            .buttonStyle(.haCompact(appearance: .plain))
                        }
                    }
                }
                if app.hasOptions {
                    optionsCard(app)
                }
                if app.network != nil {
                    networkCard(app)
                }
                if app.hasAudio {
                    audioCard
                }
            }
        } else {
            HAEmptyStateView(icon: .cogsIcon, description: strings.configurationNoConfiguration) {}
        }
    }

    // MARK: The options

    private func optionsCard(_ app: SupervisorApp) -> some View {
        HACard {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                HStack {
                    Text(strings.configurationOptionsHeader)
                        .haFont(.system(size: 20, weight: .medium))
                    Spacer(minLength: DesignSystem.Spaces.one)
                    optionsMenu
                }
                if model.isEditingText {
                    HATextArea(
                        label: strings.configurationOptionsHeader,
                        text: $model.optionsText,
                        isDisabled: model.isLocked
                    )
                    .haFont(.system(.body, design: .monospaced))
                    if model.editedOptions == nil {
                        HAAlertView(strings.configurationOptionsInvalidYaml, alertType: .error)
                    }
                } else {
                    optionsForm(app)
                }
                if let error = model.optionsError {
                    HAAlertView(error, alertType: .error)
                }
                HStack {
                    Spacer(minLength: .zero)
                    IntegrationProgressButton(strings.save, state: model.isSavingOptions ? .inProgress : .idle) {
                        Task {
                            await model.saveOptions(strings: strings)
                        }
                    }
                    .disabled(!model.canSaveOptions)
                }
            }
            .padding(DesignSystem.Spaces.two)
        }
    }

    private var optionsMenu: some View {
        Menu {
            Button(
                model.isEditingText ? strings.configurationOptionsEditInUi : strings.configurationOptionsEditInYaml
            ) {
                model.toggleText()
            }
            .disabled(!model.canShowForm || model.isLocked)
            Button(strings.configurationResetDefaults, role: .destructive) {
                confirmation = IntegrationConfirmation(
                    title: strings.configurationConfirmResetOptionsTitle,
                    text: strings.configurationConfirmResetOptionsText,
                    confirm: strings.reset
                ) {
                    await model.resetOptions(strings: strings)
                }
            }
            .disabled(model.isLocked)
        } label: {
            Label(strings.menu, systemSymbol: .ellipsis)
                .labelStyle(.iconOnly)
                .frame(width: 44, height: 44)
        }
    }

    @ViewBuilder
    private func optionsForm(_ app: SupervisorApp) -> some View {
        let schema = app.schema ?? []
        let used = AppOptionsSchema.used(schema, options: app.options)
        let language = host.context.presenter.language.language.languageCode?.identifier ?? "en"
        let shown = AppOptionsSchema.form(model.showsUnusedOptions ? schema : used)
        DashboardFormView(
            fields: HADashboardFormField.fields(.array(shown)),
            data: $model.options,
            isDisabled: model.isLocked,
            label: { field, section in
                app.optionTranslation(field.name, path: section.map { [$0] } ?? [], language: language).name
                    ?? field.name
            },
            helper: { field, section in
                app.optionTranslation(field.name, path: section.map { [$0] } ?? [], language: language).description
            }
        )
        if used.count != schema.count {
            HASwitchField(label: strings.configurationOptionsShowUnusedOptional, isOn: $model.showsUnusedOptions)
        }
    }

    // MARK: The ports

    private func networkCard(_ app: SupervisorApp) -> some View {
        let language = host.context.presenter.language.language.languageCode?.identifier ?? "en"
        let shown = model.ports.keys.sorted().filter { model.showsDisabledPorts || model.ports[$0] ?? nil != nil }
        return HACard {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                Text(strings.configurationNetworkHeader)
                    .haFont(.system(size: 20, weight: .medium))
                Text(strings.configurationNetworkIntroduction)
                    .haFont(.system(size: 14))
                    .foregroundStyle(.secondary)
                if let error = model.networkError {
                    HAAlertView(error, alertType: .error)
                }
                ForEach(shown, id: \.self) { port in
                    HANumberInput(
                        label: app.portDescription(port, language: language),
                        value: Binding(
                            get: { (model.ports[port] ?? nil).map(Double.init) },
                            set: { model.ports[port] = .some($0.map { Int($0) }) }
                        ),
                        mode: .box,
                        minimum: 0,
                        maximum: 65535,
                        unit: port,
                        isDisabled: model.isLocked
                    )
                }
                if model.ports.values.contains(where: { $0 == nil }) {
                    HASwitchField(label: strings.configurationNetworkShowDisabled, isOn: $model.showsDisabledPorts)
                }
                HStack(spacing: DesignSystem.Spaces.one) {
                    Spacer(minLength: .zero)
                    Button(strings.configurationNetworkResetDefaults) {
                        Task {
                            await model.resetNetwork(strings: strings)
                        }
                    }
                    .buttonStyle(.haCompact(.danger, appearance: .plain))
                    .disabled(model.isLocked)
                    IntegrationProgressButton(strings.save, state: model.isSavingNetwork ? .inProgress : .idle) {
                        Task {
                            await model.saveNetwork(strings: strings)
                        }
                    }
                    .disabled(!model.canSaveNetwork)
                }
            }
            .padding(DesignSystem.Spaces.two)
        }
    }

    // MARK: The audio devices

    private var audioCard: some View {
        HACard {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                Text(strings.configurationAudioHeader)
                    .haFont(.system(size: 20, weight: .medium))
                if let error = model.audioError {
                    HAAlertView(error, alertType: .error)
                }
                HASelect(
                    label: strings.configurationAudioInput,
                    options: model.inputDevices.map { HASelectOption(id: $0.id, title: $0.name) },
                    selection: $model.input
                )
                .disabled(model.isLocked)
                HASelect(
                    label: strings.configurationAudioOutput,
                    options: model.outputDevices.map { HASelectOption(id: $0.id, title: $0.name) },
                    selection: $model.output
                )
                .disabled(model.isLocked)
                HStack {
                    Spacer(minLength: .zero)
                    IntegrationProgressButton(strings.save, state: model.isSavingAudio ? .inProgress : .idle) {
                        Task {
                            await model.saveAudio(strings: strings)
                        }
                    }
                    .disabled(model.isLocked)
                }
            }
            .padding(DesignSystem.Spaces.two)
        }
    }
}

#Preview {
    let host = DashboardAppsPreviewFixtures.host()
    return NavigationStack {
        DashboardAppConfigurationPage(host: host, slug: "core_mosquitto")
    }
    .environmentObject(host.context)
}
