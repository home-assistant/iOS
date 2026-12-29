import HADashboardPanelsKit
import Shared
import SwiftUI

/// The dialog that adds a Matter device (`dialog-matter-add-device` with its steps in
/// `matter-add-device/`), in a sheet with a navigation stack of its own or pushed on one: whether the
/// device is new or already in another controller; for one in another controller, which (Google Home, Apple
/// Home, another), how to share it from there, and the setup code that controller gives, with
/// which the device is commissioned on the network; then that it is being added.
///
/// A new device is added by this device itself, with the system's Matter set-up. Once the registry
/// has the device, it is named, put in an area and given a type, and its page opens. What each step
/// does is ``MatterAddDeviceModel``'s.
struct MatterAddDeviceSheet<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardIntegrationsStrings) private var integrationsStrings
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    @StateObject private var model: MatterAddDeviceModel
    /// The address of the added device's page, once it is saved.
    @State private var devicePage: String?
    private let isPushed: Bool

    /// - Parameter isPushed: Whether the page is pushed on a stack, whose back button then leaves
    ///   it.
    init(host: Host, isPushed: Bool = false) {
        self.init(host: host, model: MatterAddDeviceModel(host: host), isPushed: isPushed)
    }

    /// A sheet driven by a model of the caller's, for previews and tests.
    init(host: Host, model: @autoclosure @escaping () -> MatterAddDeviceModel, isPushed: Bool = false) {
        self.host = host
        _model = StateObject(wrappedValue: model())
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
            if model.step.takesCode {
                bar(strings.addDeviceAddDevice, isDisabled: model.code.isEmpty) {
                    Task {
                        await model.addWithCode()
                    }
                }
            } else if model.step == .new, !host.canAddMatterDevices {
                bar(panelStrings.okLabel, isDisabled: false) {
                    dismiss()
                }
            } else if model.step == .deviceAdded {
                bar(
                    model.hasChanges ? strings.addDeviceDeviceAddedFinish : strings.addDeviceDeviceAddedSkip,
                    isDisabled: model.isSaving
                ) {
                    Task {
                        devicePage = await model.finish(
                            deviceNotSaved: { FrontendStrings.format(
                                FrontendStrings.uiPanelConfigIntegrationsConfigFlowErrorSavingDevice,
                                ["error": $0]
                            ) },
                            entityNotSaved: { FrontendStrings.format(
                                FrontendStrings.uiPanelConfigIntegrationsConfigFlowErrorSavingEntity,
                                ["error": $0]
                            ) }
                        )
                    }
                }
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        // Between the steps the page has its own way back.
        .navigationBarBackButtonHidden(isPushed && model.step.back != nil)
        .toolbar {
            if model.step.back != nil {
                ToolbarItem(placement: .cancellationAction) {
                    Button(integrationsStrings.back) {
                        model.goBack()
                    }
                }
            } else if !isPushed {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                }
            }
        }
        .interactiveDismissDisabled(model.step == .commissioning)
        .integrationError($model.error)
        .alert(
            L10n.Thread.SaveCredential.Fail.Alert.title(model.threadNetworkError ?? ""),
            isPresented: Binding(get: { model.threadNetworkError != nil }, set: { _ in })
        ) {
            Button(L10n.continueLabel) {
                Task { await model.answerThreadNetworkError(goesOn: true) }
            }
            Button(L10n.cancelLabel, role: .cancel) {
                Task { await model.answerThreadNetworkError(goesOn: false) }
            }
        } message: {
            Text(L10n.Thread.SaveCredential.Fail.Alert.message)
        }
        .integrationPush($devicePage) { _ in dismiss() }
        .task {
            model.addingFailed = strings.addDeviceAddDeviceFailed
            await model.watchDevices()
        }
        .task {
            await model.watchEntities()
        }
        .task(id: model.step) {
            if model.step == .new {
                await model.addNew()
            }
        }
    }

    @ViewBuilder
    private var content: some View {
        switch model.step {
        case .main:
            Text(strings.addDeviceMainQuestion)
            HAGroupedList {
                HAListItemButton(
                    headline: strings.addDeviceMainAnswerNew,
                    supportingText: strings.addDeviceMainAnswerNewDescription
                ) {
                    model.go(to: .new)
                }
                HAListItemButton(
                    headline: strings.addDeviceMainAnswerExisting,
                    supportingText: strings.addDeviceMainAnswerExistingDescription
                ) {
                    model.go(to: .existing)
                }
            }
        case .new:
            if host.canAddMatterDevices {
                HAProgressBar(label: strings.addDeviceNewHeader)
            } else {
                Text(strings.addDeviceNewNote)
                Text(strings.addDeviceNewDownloadApp)
            }
        case .existing:
            Text(strings.addDeviceExistingQuestion)
            HAGroupedList {
                HAListItemButton(headline: strings.addDeviceExistingAnswerGoogleHome) {
                    model.go(to: .googleHome)
                }
                HAListItemButton(headline: strings.addDeviceExistingAnswerAppleHome) {
                    model.go(to: .appleHome)
                }
                HAListItemButton(headline: strings.addDeviceExistingAnswerGeneric) {
                    model.go(to: .generic)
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
                model.go(to: .googleHomeFallback)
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
            HAInput(label: strings.addDeviceGoogleHomeFallbackPairingCode, text: $model.code, keepsCase: true)
        case .appleHome:
            steps([
                strings.addDeviceAppleHomeStep1(strings.addDeviceAppleHomeAccessorySettings),
                strings.addDeviceAppleHomeStep2(strings.addDeviceAppleHomeTurnOnPairingMode),
                strings.addDeviceAppleHomeStep3,
            ])
            Text(strings.addDeviceAppleHomeCodeInstructions)
            HAInput(label: strings.addDeviceAppleHomeSetupCode, text: $model.code, keepsCase: true)
        case .generic:
            Text(strings.addDeviceGenericCodeInstructions)
            HAInput(label: strings.addDeviceGenericSetupCode, text: $model.code, keepsCase: true)
        case .commissioning:
            HAProgressBar(label: strings.addDeviceCommissioningNote)
            Text(strings.addDeviceCommissioningNote)
                .frame(maxWidth: .infinity)
        case .deviceAdded:
            MatterAddedDeviceForm(host: host, model: model)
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
        switch model.step {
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
}

#Preview {
    NavigationStack {
        MatterAddDeviceSheet(host: DashboardIntegrationsPreviewFixtures.host())
    }
}
