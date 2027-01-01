import HADashboardUIKit
import SwiftUI

/// The addresses Home Assistant shares with other devices (`ha-config-url-form`): the one for the
/// internet, which Home Assistant Link provides when the user is logged in and says so, and the
/// one for the local network, which Home Assistant works out unless it is typed; with what the
/// frontend warns of, and Save (`config/core/update`).
struct DashboardNetworkURLSection<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    private let http: HTTPConfigState?
    @State private var form: NetworkURLForm
    @State private var isWorking = false
    @State private var error: String?
    /// Whether Save was tapped with something that is not an address: the fields then say so.
    @State private var showsValidation = false

    init(host: Host, form: NetworkURLForm, http: HTTPConfigState?) {
        self.host = host
        self.http = http
        _form = State(initialValue: form)
    }

    private var strings: SystemPagesMachineStrings {
        pagesStrings.machine
    }

    private var system: DashboardSystemStrings {
        panelStrings.system
    }

    private var isDisabled: Bool {
        isWorking || !form.canEdit
    }

    var body: some View {
        let placeholder = form.placeholderParts(http: http)
        Section {
            if !form.canEdit {
                HAAlertView(system.generalEditRequiresStorage, alertType: .info)
            }
            if let error {
                HAAlertView(error, alertType: .error)
            }
            external(placeholder: strings.urlExternalPlaceholder(placeholder.scheme, placeholder.port))
            `internal`(placeholder: strings.urlInternalPlaceholder(placeholder.scheme, placeholder.port))
            Button {
                Task {
                    await save()
                }
            } label: {
                HStack {
                    Text(system.generalSave)
                    if isWorking {
                        Spacer()
                        ProgressView()
                    }
                }
            }
            .disabled(isDisabled)
        } header: {
            Text(system.networkURLTitle)
        } footer: {
            Text(strings.urlDescription)
        }
    }

    @ViewBuilder
    private func external(placeholder: String) -> some View {
        Text(system.networkExternalURL)
            .haFont(.headline)
        if form.hasCloud {
            Toggle(system.networkUseCloud, isOn: Binding(get: { form.usesCloud }, set: { form.setUsesCloud($0) }))
                .disabled(isDisabled)
        }
        DashboardNetworkURLField(
            label: system.networkExternalURL,
            value: form.shownExternalURL,
            text: form.showsCustomExternalURL && form.canEdit ? $form.customExternalURL : nil,
            placeholder: placeholder,
            isDisabled: isDisabled,
            isInvalid: showsValidation && !NetworkURLForm.isValid(form.customExternalURL)
        )
        if form.offersCloud {
            HAAlertView(alertType: .info, narrow: true) {
                Text(strings.urlGetCloud)
            } action: {
                Button(strings.urlStartTrial) {
                    host.context.perform(.navigate(path: "/config/cloud/register"))
                }
                .buttonStyle(.haBorderless)
            }
        }
        if form.showsManageCloud {
            Button(strings.urlManageCloud) {
                host.context.perform(.navigate(path: "/config/cloud"))
            }
        }
        if form.showsRemoteNotEnabled {
            HAAlertView(alertType: .error, narrow: true) {
                Text(strings.urlRemoteNotEnabled)
            } action: {
                Button(strings.urlEnableRemote) {
                    host.context.perform(.navigate(path: "/config/cloud"))
                }
                .buttonStyle(.haBorderless)
            }
        }
    }

    @ViewBuilder
    private func `internal`(placeholder: String) -> some View {
        Text(system.networkInternalURL)
            .haFont(.headline)
        Toggle(isOn: Binding(get: { !form.showsCustomInternalURL }, set: { form.setInternalAutomatic($0) })) {
            VStack(alignment: .leading, spacing: 2) {
                Text(system.networkAutomatic)
                Text(strings.urlAutomaticDescription)
                    .haFont(.footnote)
                    .haTextStyle(.secondary)
            }
        }
        .disabled(isDisabled)
        DashboardNetworkURLField(
            label: system.networkInternalURL,
            value: form.shownInternalURL,
            text: form.showsCustomInternalURL && form.canEdit ? $form.customInternalURL : nil,
            placeholder: placeholder,
            isDisabled: isDisabled,
            isInvalid: showsValidation && !NetworkURLForm.isValid(form.customInternalURL)
        )
        if form.showsHTTPSError {
            HAAlertView(
                title: strings.urlHTTPSErrorTitle,
                alertType: form.showsCustomInternalURL ? .info : .warning
            ) {
                Text(strings.urlHTTPSErrorDescription)
            }
        }
    }

    /// `config/core/update` with the addresses typed by hand, `null` for the others.
    private func save() async {
        guard form.isValid else {
            showsValidation = true
            return
        }
        showsValidation = false
        isWorking = true
        error = nil
        defer { isWorking = false }
        let saved = form.saved
        if case let .failure(failure) = await host.systemPages(
            .saveNetworkURLs(external: saved.external, internal: saved.internal)
        ) {
            error = failure.message ?? failure.code ?? panelStrings.errorLabel
        }
    }
}

#Preview {
    List {
        DashboardNetworkURLSection(
            host: SystemPagesMachineFixtures.host(),
            form: NetworkURLForm(
                urls: SystemPagesMachineFixtures.networkURLs,
                configuration: SystemPagesMachineFixtures.configuration(supervisor: true),
                cloudStatus: nil
            ),
            http: nil
        )
    }
}
