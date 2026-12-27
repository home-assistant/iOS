import HADashboardPanelsKit
import SwiftUI

/// The options of the Matter integration (`matter-options-page`): commission a device with its
/// code, add a device another controller shared with its PIN, and give the Matter server the
/// Wi-Fi and Thread credentials it commissions with. Each asks for what it needs in an alert with
/// a field, as the frontend's prompts do.
///
/// Commissioning through the phone (`mobile_app_commisioning`) is the app's own: the row says the
/// page has no native version of it.
struct MatterOptionsPage<Host: DashboardIntegrationsHost>: View {
    private enum Prompt: String, Identifiable {
        case commission
        case shared
        case wifiName
        case wifiPassword
        case thread

        var id: String { rawValue }
    }

    @Environment(\.dashboardIntegrationsStrings) private var integrationsStrings
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @ObservedObject private var host: Host
    @State private var prompt: Prompt?
    @State private var text = ""
    @State private var networkName = ""
    @State private var isWorking = false
    @State private var error: String?

    init(host: Host) {
        self.host = host
    }

    private var strings: DashboardMatterStrings {
        integrationsStrings.matter
    }

    var body: some View {
        IntegrationPageScroll {
            HAGroupedList {
                row(
                    strings.panelMobileAppCommisioning,
                    strings.panelMobileAppCommisioningDescription,
                    strings.panelMobileAppCommisioningAction
                ) {
                    host.presentUnavailable(strings.panelMobileAppCommisioning)
                }
                row(
                    strings.panelCommissionDevice,
                    strings.panelCommissionDeviceDescription,
                    strings.panelCommissionDeviceAction
                ) {
                    ask(.commission)
                }
                row(
                    strings.panelAddSharedDevice,
                    strings.panelAddSharedDeviceDescription,
                    strings.panelAddSharedDeviceAction
                ) {
                    ask(.shared)
                }
                row(
                    strings.panelSetWifiCredentials,
                    strings.panelSetWifiCredentialsDescription,
                    strings.panelSetWifiCredentialsAction
                ) {
                    ask(.wifiName)
                }
                row(
                    strings.panelSetThreadCredentials,
                    strings.panelSetThreadCredentialsDescription,
                    strings.panelSetThreadCredentialsAction
                ) {
                    ask(.thread)
                }
            }
            if isWorking {
                HAProgressBar(label: strings.panelOptionsTitle)
            }
        }
        .navigationTitle(strings.panelOptionsTitle)
        .navigationBarTitleDisplayMode(.inline)
        .alert(promptTitle, isPresented: Binding(get: { prompt != nil }, set: {
            if !$0 {
                prompt = nil
            }
        }), presenting: prompt) { asked in
            if asked == .wifiPassword {
                SecureField(promptLabel(asked), text: $text)
            } else {
                TextField(promptLabel(asked), text: $text)
                    .keyboardType(asked == .shared ? .numberPad : .default)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }
            Button(promptConfirm(asked)) {
                submit(asked)
            }
            Button(panelStrings.cancelLabel, role: .cancel) {}
        }
        .integrationError($error)
    }

    private func row(
        _ headline: String,
        _ description: String,
        _ action: String,
        perform: @escaping () -> Void
    ) -> some View {
        HStack(spacing: DesignSystem.Spaces.two) {
            VStack(alignment: .leading, spacing: .zero) {
                Text(headline)
                Text(description)
                    .haFont(.system(size: 12))
                    .foregroundStyle(.secondary)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            Button(action, action: perform)
                .buttonStyle(.haCompact(appearance: .plain))
                .disabled(isWorking)
        }
        .haFont(.system(size: 14))
        .padding(DesignSystem.Spaces.oneAndHalf)
        .haThemedText()
        .background(Color.haCardBackground)
    }

    private func ask(_ asked: Prompt) {
        text = ""
        prompt = asked
    }

    private var promptTitle: String {
        switch prompt {
        case .commission: strings.panelPromptsCommissionDeviceTitle
        case .shared: strings.panelPromptsAddSharedDeviceTitle
        case .wifiName: strings.panelPromptsNetworkNameTitle
        case .wifiPassword: strings.panelPromptsPasscodeTitle
        case .thread: strings.panelPromptsSetThreadTitle
        case nil: ""
        }
    }

    private func promptLabel(_ asked: Prompt) -> String {
        switch asked {
        case .commission: strings.panelPromptsCommissionDeviceInputLabel
        case .shared: strings.panelPromptsAddSharedDeviceInputLabel
        case .wifiName: strings.panelPromptsNetworkNameInputLabel
        case .wifiPassword: strings.panelPromptsPasscodeInputLabel
        case .thread: strings.panelPromptsSetThreadInputLabel
        }
    }

    private func promptConfirm(_ asked: Prompt) -> String {
        switch asked {
        case .commission: strings.panelPromptsCommissionDeviceConfirm
        case .shared: strings.panelPromptsAddSharedDeviceConfirm
        case .wifiName: strings.panelPromptsNetworkNameConfirm
        case .wifiPassword: strings.panelPromptsPasscodeConfirm
        case .thread: strings.panelPromptsSetThreadConfirm
        }
    }

    /// As the frontend: nothing is sent for an empty answer, and the Wi-Fi's name is followed by
    /// the question for its password.
    private func submit(_ asked: Prompt) {
        let answer = text
        guard !answer.isEmpty else {
            return
        }
        switch asked {
        case .commission:
            send(.commission(code: answer, networkOnly: false))
        case .shared:
            guard let pin = Int(answer) else {
                return
            }
            send(.commissionOnNetwork(pin: pin))
        case .wifiName:
            networkName = answer
            // Asked once this alert is gone.
            Task {
                try? await Task.sleep(for: .milliseconds(400))
                ask(.wifiPassword)
            }
        case .wifiPassword:
            send(.setWifiCredentials(networkName: networkName, password: answer))
        case .thread:
            send(.setThread(dataset: answer))
        }
    }

    private func send(_ request: MatterServerRequest) {
        Task {
            isWorking = true
            defer { isWorking = false }
            if case let .failure(failure) = await host.integrations(.matter(request)) {
                error = failure.message ?? panelStrings.errorLabel
            }
        }
    }
}

#Preview {
    NavigationStack {
        MatterOptionsPage(host: DashboardIntegrationsPreviewFixtures.host())
    }
}
