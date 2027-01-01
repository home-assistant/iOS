import HADashboardUIKit
import SwiftUI

/// The HTTP server's settings (`ha-config-http-form`): the port, and folded away the SSL/TLS,
/// reverse proxy, IP banning and other settings, drawn by the kit's form from the frontend's
/// schema, with what the frontend warns of above them.
///
/// Saving restarts Home Assistant on the new settings as a trial that the server rolls back
/// unless it is confirmed: the frontend asks before it saves ("Restart required"), and so does
/// this. Where the address changes with the port or the certificate, the new one is said once the
/// restart is under way.
struct DashboardNetworkHTTPSection<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    private let state: HTTPConfigState
    /// The settings as they are edited, with the form's "unlimited" switch.
    @State private var data: [String: HADashboardValue]
    /// The settings before the last change of the form, to tell what the change was.
    @State private var config: [String: HADashboardValue]
    @State private var lastThreshold: Double?
    @State private var revertedPending: [String: HADashboardValue]?
    @State private var error: String?
    @State private var fieldErrors: [String: String] = [:]
    @State private var isSaving = false
    @State private var showsNoChanges = false
    @State private var isAskingToSave = false
    @State private var notice: DashboardMachineNotice?

    init(host: Host, state: HTTPConfigState) {
        self.host = host
        self.state = state
        _config = State(initialValue: state.stable)
        _data = State(initialValue: HTTPConfigForm.formData(state.stable))
        _revertedPending = State(initialValue: state.revertedPending)
    }

    private var strings: SystemPagesMachineStrings {
        pagesStrings.machine
    }

    private var defaultPort: Int {
        state.defaultConfig?[HTTPConfigField.serverPort.rawValue]?.intValue ?? 8123
    }

    var body: some View {
        Section {
            alerts
            DashboardFormView(
                fields: HADashboardFormField.fields(HTTPConfigForm.schema(
                    isUnlimited: data[HTTPConfigForm.unlimitedKey]?.boolValue ?? false,
                    hasPeerCertificate: config[HTTPConfigField.sslPeerCertificate.rawValue]?.stringValue?
                        .isEmpty == false,
                    sectionTitle: strings.httpSectionTitle,
                    profile: strings.httpProfile
                )),
                data: Binding(get: { data }, set: { changed($0) }),
                errors: fieldErrors,
                isDisabled: isSaving,
                label: { field, _ in strings.httpFieldLabel(field.name) },
                helper: { field, _ in strings.httpFieldHelper(field.name, defaultPort: defaultPort) }
            )
            .environmentObject(host.context)
            Button {
                save()
            } label: {
                HStack {
                    Text(strings.httpSave)
                    if isSaving {
                        Spacer()
                        ProgressView()
                    }
                }
            }
            .disabled(isSaving)
            .confirmationDialog(strings.httpSaveConfirmTitle, isPresented: $isAskingToSave, titleVisibility: .visible) {
                Button(strings.httpSaveConfirmAction) {
                    Task {
                        await send()
                    }
                }
                Button(panelStrings.cancelLabel, role: .cancel) {}
            } message: {
                Text(strings.httpSaveConfirmText)
            }
            .machineNotice($notice)
        } header: {
            Text(strings.httpTitle)
        } footer: {
            Text(strings.httpDescription)
        }
    }

    @ViewBuilder
    private var alerts: some View {
        if let type = state.activeConfigType, type.isFallback {
            HAAlertView(
                type == .defaultLegacyPort ? strings.httpRunningDefaultLegacyPort : strings.httpRunningDefault,
                alertType: .warning
            )
        }
        if revertedPending != nil {
            HAAlertView(alertType: .warning, narrow: true) {
                Text(
                    state.wasNotConfirmed
                        ? strings.httpRevertedNotConfirmed
                        : strings.httpRevertedFailed(state.revertReason)
                )
            } action: {
                Button(strings.httpRevertedAction) {
                    reviewReverted()
                }
                .buttonStyle(.haBorderless)
            }
        }
        if HTTPConfigForm.isPortChanged(stable: state.stable, config: config) {
            HAAlertView(strings.httpPortWarning, alertType: .warning)
        }
        if HTTPConfigForm.hasListenAddresses(config) {
            HAAlertView(strings.httpServerHostWarning, alertType: .warning)
        }
        if let error {
            HAAlertView(error, alertType: .error)
        }
        if showsNoChanges {
            HAAlertView(strings.httpSaveNoChanges, alertType: .success)
        }
    }

    /// The form changed: the settings are worked out again, and what was said of the last save
    /// is taken down.
    private func changed(_ newData: [String: HADashboardValue]) {
        config = HTTPConfigForm.config(fromFormData: newData, previous: config, lastThreshold: &lastThreshold)
        data = HTTPConfigForm.formData(config)
        error = nil
        fieldErrors = [:]
        showsNoChanges = false
    }

    /// Puts the settings that were rolled back into the form, to be fixed and saved again.
    private func reviewReverted() {
        guard let revertedPending else {
            return
        }
        config = revertedPending
        data = HTTPConfigForm.formData(revertedPending)
        self.revertedPending = nil
    }

    /// Checks what is typed, says so when nothing changed, and asks before it restarts.
    private func save() {
        let invalid = HTTPConfigForm.invalidFields(config)
        guard invalid.isEmpty else {
            fieldErrors = Dictionary(uniqueKeysWithValues: invalid.map { ($0.rawValue, strings.httpInvalid($0)) })
            return
        }
        guard HTTPConfigForm.submission(state.stable) != HTTPConfigForm.submission(config) else {
            showsNoChanges = true
            return
        }
        isAskingToSave = true
    }

    /// `http/config/configure`. The restart usually drops the connection before the server
    /// answers, which is no failure.
    private func send() async {
        // Worked out before the restart drops the connection.
        let current = await host.serverURL("/")
        let newAddress = current.flatMap {
            HTTPConfigForm.newAddress(current: $0, stable: state.stable, config: config)
        }
        isSaving = true
        error = nil
        fieldErrors = [:]
        showsNoChanges = false
        defer { isSaving = false }
        switch await host.systemPages(.saveHTTPConfig(HTTPConfigForm.submission(config))) {
        case let .success(result):
            if result["restart"]?.boolValue != true {
                showsNoChanges = true
            } else {
                sayNewAddress(newAddress)
            }
        case let .failure(failure):
            if DashboardHTTPPendingConfigView<Host>.isConnectionLost(failure) {
                sayNewAddress(newAddress)
                return
            }
            let said = HTTPConfigForm.failure(code: failure.code, message: failure.message)
            let message = said.message ?? strings.httpSaveError
            if let field = said.field {
                // Said above the form too: the field may be in a section that is folded away.
                error = "\(strings.httpFieldLabel(field.rawValue)): \(message)"
                fieldErrors = [field.rawValue: message]
            } else {
                error = message
            }
        }
    }

    private func sayNewAddress(_ address: URL?) {
        guard let address else {
            return
        }
        notice = DashboardMachineNotice(
            title: strings.httpRestartAddressTitle,
            message: "\(strings.httpRestartAddressText)\n\(address.absoluteString)\n\n\(strings.httpRestartAddressNote)"
        )
    }
}

#Preview {
    List {
        DashboardNetworkHTTPSection(
            host: SystemPagesMachineFixtures.host(),
            state: HTTPConfigState(stable: ["server_port": 8123, "ssl_profile": "modern_v6"])
        )
    }
}
