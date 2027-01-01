import HADashboardPanelsKit
import Shared
import SwiftUI

/// The dialog that adds a Matter device (`dialog-matter-add-device` with its steps in
/// `matter-add-device/`), in a sheet with a navigation stack of its own or pushed on one: whether the
/// device is new or already in another controller; for one in another controller, which (Google Home, Apple
/// Home, another), how to share it from there, and the setup code that controller gives, with
/// which the device is commissioned on the network; then that it is being added.
///
/// Each step is pushed over the one before it. A new device is added by this device itself, with the
/// system's Matter set-up. Once the registry has the device, it is named, put in an area and given a type,
/// and its page opens. What each step does is ``MatterAddDeviceModel``'s.
struct MatterAddDeviceSheet<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    @StateObject private var model: MatterAddDeviceModel
    /// Watches for the added device, whichever step is shown.
    @StateObject private var tasks = FlowTasks()
    @StateObject private var exit = StepsExit()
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

    var body: some View {
        PushedSteps(model: model, count: { $0.path.count }, onBack: { $0.goBack(to: $1) }) { index in
            if index == 0 {
                page(model.path.step(at: index), at: index)
            } else {
                // What surrounds the flow is not around a page pushed on its stack.
                page(model.path.step(at: index), at: index)
                    .modifier(host.surroundings())
            }
        }
        .stepsExit(exit)
        .interactiveDismissDisabled(model.step == .commissioning)
        .task {
            model.addingFailed = FrontendStrings.uiDialogsMatterAddDeviceAddDeviceFailed
            tasks.start("devices") { [model] in await model.watchDevices() }
            tasks.start("entities") { [model] in await model.watchEntities() }
        }
    }

    /// Leaves the sheet, or the page the flow is, from any step.
    private func leave() {
        exit.leave(isPushed: isPushed, or: dismiss)
    }

    private func page(_ step: MatterAddDeviceStep, at index: Int) -> some View {
        let isTop = index == model.path.count - 1
        // Neither what is being added nor what was added is gone back from.
        let goesBack = index == 0 ? isPushed : step.back != nil
        return IntegrationPageScroll {
            content(of: step)
        }
        .dashboardBottomButtons {
            bottomButton(of: step)
        }
        .navigationTitle(title(of: step))
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(!goesBack)
        .toolbar {
            if !goesBack {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton(alternativeAction: leave)
                }
            }
        }
        .interactiveDismissDisabled(step == .commissioning)
        .integrationError(Binding(get: { isTop ? model.error : nil }, set: { model.error = $0 }))
        .alert(
            L10n.Thread.SaveCredential.Fail.Alert.title(model.threadNetworkError ?? ""),
            isPresented: Binding(get: { isTop && model.threadNetworkError != nil }, set: { _ in })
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
        .integrationPush(Binding(get: { isTop ? devicePage : nil }, set: { devicePage = $0 })) { _ in leave() }
        .task {
            if step == .new {
                await model.addNew()
            }
        }
    }

    @ViewBuilder
    private func bottomButton(of step: MatterAddDeviceStep) -> some View {
        if step.takesCode {
            bar(FrontendStrings.uiDialogsMatterAddDeviceAddDevice, isDisabled: model.code.isEmpty) {
                Task {
                    await model.addWithCode()
                }
            }
        } else if step == .new, !host.canAddMatterDevices {
            bar(panelStrings.okLabel, isDisabled: false) {
                leave()
            }
        } else if step == .deviceAdded {
            bar(
                model.hasChanges ? FrontendStrings.uiDialogsMatterAddDeviceDeviceAddedFinish : FrontendStrings
                    .uiDialogsMatterAddDeviceDeviceAddedSkip,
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

    @ViewBuilder
    private func content(of step: MatterAddDeviceStep) -> some View {
        switch step {
        case .main:
            Text(FrontendStrings.uiDialogsMatterAddDeviceMainQuestion)
            HAGroupedList {
                HAListItemButton(
                    headline: FrontendStrings.uiDialogsMatterAddDeviceMainAnswerNew,
                    supportingText: FrontendStrings.uiDialogsMatterAddDeviceMainAnswerNewDescription
                ) {
                    model.go(to: .new)
                }
                HAListItemButton(
                    headline: FrontendStrings.uiDialogsMatterAddDeviceMainAnswerExisting,
                    supportingText: FrontendStrings.uiDialogsMatterAddDeviceMainAnswerExistingDescription
                ) {
                    model.go(to: .existing)
                }
            }
        case .new:
            if host.canAddMatterDevices {
                HAProgressBar(label: FrontendStrings.uiDialogsMatterAddDeviceNewHeader)
            } else {
                Text(FrontendStrings.uiDialogsMatterAddDeviceNewNote)
                Text(FrontendStrings.uiDialogsMatterAddDeviceNewDownloadApp)
            }
        case .existing:
            Text(FrontendStrings.uiDialogsMatterAddDeviceExistingQuestion)
            HAGroupedList {
                HAListItemButton(headline: FrontendStrings.uiDialogsMatterAddDeviceExistingAnswerGoogleHome) {
                    model.go(to: .googleHome)
                }
                HAListItemButton(headline: FrontendStrings.uiDialogsMatterAddDeviceExistingAnswerAppleHome) {
                    model.go(to: .appleHome)
                }
                HAListItemButton(headline: FrontendStrings.uiDialogsMatterAddDeviceExistingAnswerGeneric) {
                    model.go(to: .generic)
                }
            }
        case .googleHome:
            steps([
                FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeStep1,
                FrontendStrings.format(
                    FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeStep2,
                    [
                        "linked_matter_apps_services": FrontendStrings
                            .uiDialogsMatterAddDeviceGoogleHomeLinkedMatterAppsServices,
                    ]
                ),
                FrontendStrings.format(
                    FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeStep3,
                    [
                        "link_apps_services": FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeLinkAppsServices,
                        "home_assistant": "Home Assistant",
                    ]
                ),
            ])
            Text(FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeRedirect)
                .foregroundStyle(.secondary)
            Button(FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeNoHomeAssistant) {
                model.go(to: .googleHomeFallback)
            }
            .buttonStyle(.haCompact(appearance: .plain))
        case .googleHomeFallback:
            steps([
                FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeFallbackStep1,
                FrontendStrings.format(
                    FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeFallbackStep2,
                    [
                        "linked_matter_apps_services": FrontendStrings
                            .uiDialogsMatterAddDeviceGoogleHomeFallbackLinkedMatterAppsServices,
                    ]
                ),
                FrontendStrings.format(
                    FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeFallbackStep3,
                    [
                        "link_apps_services": FrontendStrings
                            .uiDialogsMatterAddDeviceGoogleHomeFallbackLinkAppsServices,
                        "use_pairing_code": FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeFallbackUsePairingCode,
                    ]
                ),
            ])
            Text(FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeFallbackCodeInstructions)
            HAInput(
                label: FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeFallbackPairingCode,
                text: $model.code,
                keepsCase: true
            )
        case .appleHome:
            steps([
                FrontendStrings.format(
                    FrontendStrings.uiDialogsMatterAddDeviceAppleHomeStep1,
                    ["accessory_settings": FrontendStrings.uiDialogsMatterAddDeviceAppleHomeAccessorySettings]
                ),
                FrontendStrings.format(
                    FrontendStrings.uiDialogsMatterAddDeviceAppleHomeStep2,
                    ["turn_on_pairing_mode": FrontendStrings.uiDialogsMatterAddDeviceAppleHomeTurnOnPairingMode]
                ),
                FrontendStrings.uiDialogsMatterAddDeviceAppleHomeStep3,
            ])
            Text(FrontendStrings.uiDialogsMatterAddDeviceAppleHomeCodeInstructions)
            HAInput(
                label: FrontendStrings.uiDialogsMatterAddDeviceAppleHomeSetupCode,
                text: $model.code,
                keepsCase: true
            )
        case .generic:
            Text(FrontendStrings.uiDialogsMatterAddDeviceGenericCodeInstructions)
            HAInput(label: FrontendStrings.uiDialogsMatterAddDeviceGenericSetupCode, text: $model.code, keepsCase: true)
        case .commissioning:
            HAProgressBar(label: FrontendStrings.uiDialogsMatterAddDeviceCommissioningNote)
            Text(FrontendStrings.uiDialogsMatterAddDeviceCommissioningNote)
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

    private func title(of step: MatterAddDeviceStep) -> String {
        switch step {
        case .main: FrontendStrings.uiDialogsMatterAddDeviceMainHeader
        case .new: FrontendStrings.uiDialogsMatterAddDeviceNewHeader
        case .existing: FrontendStrings.uiDialogsMatterAddDeviceExistingHeader
        case .googleHome: FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeHeader
        case .googleHomeFallback: FrontendStrings.uiDialogsMatterAddDeviceGoogleHomeFallbackHeader
        case .appleHome: FrontendStrings.uiDialogsMatterAddDeviceAppleHomeHeader
        case .generic: FrontendStrings.uiDialogsMatterAddDeviceGenericHeader
        case .commissioning: FrontendStrings.uiDialogsMatterAddDeviceCommissioningHeader
        case .deviceAdded: FrontendStrings.uiDialogsMatterAddDeviceDeviceAddedHeader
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
