import HADashboardPanelsKit
import SwiftUI

/// The dialog that adds a Matter device (`dialog-matter-add-device` with its steps in
/// `matter-add-device/`), in a sheet with a navigation stack of its own or pushed on one: whether the
/// device is new or already in another controller; for one in another controller, which (Google Home, Apple
/// Home, another), how to share it from there, and the setup code that controller gives, with
/// which the device is commissioned on the network; then that it is being added.
///
/// A new device is commissioned by the phone itself (the system's Matter set-up, which the app
/// starts): that hand-over is the app's, and the step says the page has no native version of it.
/// So is Google Home's direct link to the app. Once the server has commissioned a device the
/// frontend waits for it in the registry and offers to name it; here the sheet says it was added
/// and the device is found on the devices' page.
struct MatterAddDeviceSheet<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardIntegrationsStrings) private var integrationsStrings
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    @State private var step = MatterAddDeviceStep.main
    @State private var code = ""
    @State private var error: String?
    private let isPushed: Bool

    /// - Parameter isPushed: Whether the page is pushed on a stack, whose back button then leaves
    ///   it.
    init(host: Host, isPushed: Bool = false) {
        self.host = host
        self.isPushed = isPushed
    }

    private var strings: DashboardMatterStrings {
        integrationsStrings.matter
    }

    var body: some View {
        IntegrationPageScroll {
            content
        }
        .dashboardBottomButtons {
            if step.takesCode {
                bar(strings.addDeviceAddDevice, isDisabled: code.isEmpty) {
                    Task {
                        await commission()
                    }
                }
            } else if step == .new {
                bar(strings.addDeviceAddDevice, isDisabled: false) {
                    host.presentUnavailable(strings.addDeviceMainAnswerNew)
                }
            } else if step == .deviceAdded {
                bar(strings.addDeviceDeviceAddedFinish, isDisabled: false) {
                    dismiss()
                }
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        // Between the steps the page has its own way back.
        .navigationBarBackButtonHidden(isPushed && step.back != nil)
        .toolbar {
            if let back = step.back {
                ToolbarItem(placement: .cancellationAction) {
                    Button(integrationsStrings.back) {
                        code = ""
                        step = back
                    }
                }
            } else if !isPushed {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                }
            }
        }
        .interactiveDismissDisabled(step == .commissioning)
        .integrationError($error)
    }

    @ViewBuilder
    private var content: some View {
        switch step {
        case .main:
            Text(strings.addDeviceMainQuestion)
            HAGroupedList {
                HAListItemButton(
                    headline: strings.addDeviceMainAnswerNew,
                    supportingText: strings.addDeviceMainAnswerNewDescription
                ) {
                    step = .new
                }
                HAListItemButton(
                    headline: strings.addDeviceMainAnswerExisting,
                    supportingText: strings.addDeviceMainAnswerExistingDescription
                ) {
                    step = .existing
                }
            }
        case .new:
            Text(strings.addDeviceNewNote)
        case .existing:
            Text(strings.addDeviceExistingQuestion)
            HAGroupedList {
                HAListItemButton(headline: strings.addDeviceExistingAnswerGoogleHome) {
                    step = .googleHome
                }
                HAListItemButton(headline: strings.addDeviceExistingAnswerAppleHome) {
                    step = .appleHome
                }
                HAListItemButton(headline: strings.addDeviceExistingAnswerGeneric) {
                    step = .generic
                }
            }
        case .googleHome:
            steps([
                strings.addDeviceGoogleHomeStep1,
                strings.addDeviceGoogleHomeStep2(strings.addDeviceGoogleHomeLinkedMatterAppsServices),
                strings.addDeviceGoogleHomeStep3(strings.addDeviceGoogleHomeLinkAppsServices, "Home Assistant"),
            ])
            Text(strings.addDeviceGoogleHomeRedirect)
                .foregroundStyle(.secondary)
            Button(strings.addDeviceGoogleHomeNoHomeAssistant) {
                step = .googleHomeFallback
            }
            .buttonStyle(.haCompact(appearance: .plain))
        case .googleHomeFallback:
            steps([
                strings.addDeviceGoogleHomeFallbackStep1,
                strings.addDeviceGoogleHomeFallbackStep2(strings.addDeviceGoogleHomeFallbackLinkedMatterAppsServices),
                strings.addDeviceGoogleHomeFallbackStep3(
                    strings.addDeviceGoogleHomeFallbackLinkAppsServices,
                    strings.addDeviceGoogleHomeFallbackUsePairingCode
                ),
            ])
            Text(strings.addDeviceGoogleHomeFallbackCodeInstructions)
            HAInput(label: strings.addDeviceGoogleHomeFallbackPairingCode, text: $code, keepsCase: true)
        case .appleHome:
            steps([
                strings.addDeviceAppleHomeStep1(strings.addDeviceAppleHomeAccessorySettings),
                strings.addDeviceAppleHomeStep2(strings.addDeviceAppleHomeTurnOnPairingMode),
                strings.addDeviceAppleHomeStep3,
            ])
            Text(strings.addDeviceAppleHomeCodeInstructions)
            HAInput(label: strings.addDeviceAppleHomeSetupCode, text: $code, keepsCase: true)
        case .generic:
            Text(strings.addDeviceGenericCodeInstructions)
            HAInput(label: strings.addDeviceGenericSetupCode, text: $code, keepsCase: true)
        case .commissioning:
            HAProgressBar(label: strings.addDeviceCommissioningNote)
            Text(strings.addDeviceCommissioningNote)
                .frame(maxWidth: .infinity)
        case .deviceAdded:
            HAAlertView(strings.addDeviceDeviceAddedHeader, alertType: .success)
        }
    }

    private func steps(_ texts: [String]) -> some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            ForEach(Array(texts.enumerated()), id: \.offset) { index, text in
                HStack(alignment: .firstTextBaseline, spacing: DesignSystem.Spaces.one) {
                    Text("\(index + 1).")
                        .foregroundStyle(.secondary)
                    Text(text)
                }
            }
        }
    }

    private var title: String {
        switch step {
        case .main: strings.addDeviceMainHeader
        case .new: strings.addDeviceNewHeader
        case .existing: strings.addDeviceExistingHeader
        case .googleHome: strings.addDeviceGoogleHomeHeader
        case .googleHomeFallback: strings.addDeviceGoogleHomeFallbackHeader
        case .appleHome: strings.addDeviceAppleHomeHeader
        case .generic: strings.addDeviceGenericHeader
        case .commissioning: strings.addDeviceCommissioningHeader
        case .deviceAdded: strings.addDeviceDeviceAddedHeader
        }
    }

    private func bar(_ title: String, isDisabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .frame(maxWidth: .infinity)
        }
        .buttonStyle(.primaryButton)
        .disabled(isDisabled)
    }

    /// As the frontend: the device is commissioned on the network only (it is already on one),
    /// and a failure goes back to the step with its code.
    private func commission() async {
        let saved = step
        step = .commissioning
        switch await host.integrations(.matter(.commission(code: code, networkOnly: true))) {
        case .success:
            step = .deviceAdded
        case .failure:
            step = saved
            error = strings.addDeviceAddDeviceFailed
        }
    }
}

#Preview {
    NavigationStack {
        MatterAddDeviceSheet(host: DashboardIntegrationsPreviewFixtures.host())
    }
}
