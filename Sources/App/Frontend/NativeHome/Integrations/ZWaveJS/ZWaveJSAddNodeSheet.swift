import HADashboardPanelsKit
import Shared
import SwiftUI

/// The dialog that adds a Z-Wave device (`dialog-zwave_js-add-node` with its steps in
/// `add-node/`), in a sheet with a navigation stack of its own. Where the controller supports
/// SmartStart it first offers the ways to add a device: its QR code, typed (scanning one is the
/// app's camera, which this page does not have: it says so), or a search. A search starts an
/// inclusion over its subscription, for five minutes at most, with the security options a step
/// away; the controller then asks what the device needs (its PIN, the security classes to grant),
/// interviews it, and the device is named and given an area. A SmartStart code provisions the
/// device instead, which is then waited for.
///
/// Each step is pushed over the one before it. Leaving the sheet stops the inclusion, as closing the
/// frontend's dialog does. What the steps do is ``ZWaveJSAddNodeModel``'s.
///
/// Naming the device saves its name and area; the frontend also renames the device's entities to
/// match, which is left to the device's own page.
struct ZWaveJSAddNodeSheet<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    @StateObject private var model: ZWaveJSAddNodeModel
    /// Stops the inclusion once the dialog is gone, whichever step it was on.
    @StateObject private var tasks = FlowTasks()
    @StateObject private var exit = StepsExit()
    private let isPushed: Bool

    /// - Parameters:
    ///   - longRangeSupported: whether the controller supports Z-Wave Long Range.
    ///   - inclusionOngoing: the controller is already including: the search is shown at once.
    ///   - isPushed: whether the page is pushed on a stack, whose back button then leaves it.
    init(
        host: Host,
        entryId: String,
        longRangeSupported: Bool = false,
        inclusionOngoing: Bool = false,
        isPushed: Bool = false
    ) {
        self.host = host
        self.isPushed = isPushed
        _model = StateObject(wrappedValue: ZWaveJSAddNodeModel(
            host: host,
            entryId: entryId,
            longRangeSupported: longRangeSupported,
            inclusionOngoing: inclusionOngoing
        ))
    }

    var body: some View {
        PushedSteps(model: model, count: { $0.path.count }, onBack: { $0.goBack(to: $1) }) { index in
            if index == 0 {
                page(at: index)
            } else {
                // What surrounds the flow is not around a page pushed on its stack.
                page(at: index)
                    .modifier(host.surroundings())
            }
        }
        .stepsExit(exit)
        .interactiveDismissDisabled(model.flow.stage.preventsClose)
        .task {
            tasks.onEnd = { [model] in model.stop() }
            await model.begin()
        }
    }

    /// Leaves the sheet, or the page the flow is, from any step.
    private func leave() {
        exit.leave(isPushed: isPushed, or: dismiss)
    }

    private func page(at index: Int) -> some View {
        let stage = model.stage(at: index)
        let isTop = index == model.path.count - 1
        let goesBack = index == 0 ? isPushed : !isTop || model.canGoBack
        return IntegrationPageScroll {
            content(at: stage)
        }
        .dashboardBottomButtons {
            if let action = primaryAction(at: stage) {
                Button(action: action.run) {
                    Text(action.title)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.primaryButton)
                .disabled(action.isDisabled)
            }
        }
        .navigationTitle(ZWaveJSWords.addNodeTitle(for: stage))
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(!goesBack)
        .toolbar {
            if !goesBack {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton(alternativeAction: leave)
                }
            }
        }
        .interactiveDismissDisabled(stage.preventsClose)
        .integrationPush(Binding(
            get: { isTop ? model.devicePage : nil },
            set: { model.devicePage = $0 }
        )) { _ in leave() }
        // On the page that is shown: one that others cover is not told.
        .onChange(of: model.isLeft) { isLeft in
            if isLeft, isTop {
                leave()
            }
        }
    }

    // MARK: Steps

    @ViewBuilder
    private func content(at stage: ZWaveJSAddNodeStage) -> some View {
        switch stage {
        case .selectMethod, .selectOtherMethod, .qrScan:
            HAGroupedList {
                HAListItemButton(
                    headline: FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectMethodQrCodeWebcam,
                    supportingText: FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectMethodQrCodeWebcamDescription,
                    icon: .qrcodeScanIcon
                ) {
                    // The camera is the app's: no native version here yet.
                    host.presentUnavailable(FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectMethodQrCodeWebcam)
                }
                HAListItemButton(
                    headline: FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectMethodQrCodeManual,
                    supportingText: FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectMethodQrCodeManualDescription,
                    icon: .keyboardIcon
                ) {
                    model.typeCode()
                }
                HAListItemButton(
                    headline: FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectMethodSearchDevice,
                    supportingText: FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectMethodSearchDeviceDescription,
                    icon: .magnifyIcon
                ) {
                    model.search()
                }
            }
        case .qrCodeInput:
            Text(FrontendStrings.uiPanelConfigZwaveJsAddNodeQrManualText)
            HAInput(
                label: FrontendStrings.uiPanelConfigZwaveJsAddNodeQrManualPlaceholder,
                text: $model.code,
                isRequired: true,
                keepsCase: true
            )
        case .searchDevices, .searchSmartStartDevice, .searchS2Device:
            searching(at: stage)
        case .chooseSecurityStrategy:
            HARadioGroup(
                label: FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectStrategyTitle,
                options: [
                    strategyOption(
                        .default,
                        FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectStrategyDefaultLabel,
                        FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectStrategyDefaultDescription
                    ),
                    strategyOption(
                        .securityS0,
                        FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectStrategyS0Label,
                        FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectStrategyS0Description
                    ),
                    strategyOption(
                        .insecure,
                        FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectStrategyInsecureLabel,
                        FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectStrategyInsecureDescription
                    ),
                ],
                selection: Binding(get: { model.flow.inclusionStrategy?.rawValue }, set: {
                    model.flow.inclusionStrategy = $0.flatMap(ZWaveJSInclusionStrategy.init(rawValue:))
                })
            )
        case .configureDevice:
            configureDevice
        case .validateDSKEnterPIN:
            if let error = model.flow.error {
                HAAlertView(error, alertType: .error)
            }
            Text(FrontendStrings.uiPanelConfigZwaveJsAddNodeValidateDskPinText)
            HAInput(
                label: FrontendStrings.uiPanelConfigZwaveJsAddNodeValidateDskPinPlaceholder,
                text: $model.pin,
                isRequired: true,
                type: .number
            )
            if let dsk = model.flow.dsk {
                HACodeText(dsk)
            }
        case .interviewing, .waitingForDevice, .renameDevice:
            HAProgressBar(
                value: stage == .interviewing ? model.flow.interviewProgress.map { $0 / 100 } : nil,
                label: loadingText(at: stage)
            )
            Text(loadingText(at: stage))
                .frame(maxWidth: .infinity)
        case .addedInsecure:
            HAAlertView(
                [
                    model.flow.lowSecurityReason.flatMap(ZWaveJSWords.lowSecurityReason),
                    FrontendStrings.format(
                        FrontendStrings.uiPanelConfigZwaveJsAddNodeAddedInsecureAddedInsecurelyText,
                        ["deviceName": model.flow.deviceName]
                    ),
                    FrontendStrings.uiPanelConfigZwaveJsAddNodeAddedInsecureTryAgainText,
                ].compactMap { $0 }.joined(separator: "\n\n"),
                alertType: .warning
            )
        case .grantSecurityClasses:
            if let error = model.flow.error {
                HAAlertView(error, alertType: .error)
            }
            HACheckboxList(
                label: FrontendStrings.uiPanelConfigZwaveJsAddNodeGrantSecurityClassesDescription,
                options: model.flow.requestedSecurityClasses.map { HAChoiceOption(
                    id: $0.rawValue,
                    label: ZWaveJSWords.securityClass($0)
                ) },
                selection: Binding(
                    get: { model.flow.selectedSecurityClasses.map(\.rawValue) },
                    set: { model.flow.selectedSecurityClasses = $0.map { ZWaveJSSecurityClass(number: $0) } }
                )
            )
        case .failed, .timedOut:
            HAAlertView(
                model.flow.error ?? FrontendStrings.uiPanelConfigZwaveJsAddNodeCheckLogs,
                title: FrontendStrings.uiPanelConfigZwaveJsAddNodeInclusionFailed,
                alertType: .error
            )
            if let deviceId = model.flow.deviceId {
                Button(FrontendStrings.uiPanelConfigZwaveJsAddNodeAddedInsecureViewDevice) {
                    model.devicePage = RegistriesRoute.device(deviceId: deviceId).address
                }
                .buttonStyle(.haCompact(appearance: .plain))
            }
        case .loading:
            HAProgressBar(label: FrontendStrings.uiPanelConfigZwaveJsAddNodeTitle)
        }
    }

    private func strategyOption(
        _ strategy: ZWaveJSInclusionStrategy,
        _ label: String,
        _ description: String
    ) -> HAChoiceOption<Int> {
        HAChoiceOption(id: strategy.rawValue, label: "\(label)\n\(description)")
    }

    private func loadingText(at stage: ZWaveJSAddNodeStage) -> String {
        stage == .renameDevice ? FrontendStrings.uiPanelConfigZwaveJsAddNodeSavingDevice : FrontendStrings
            .uiPanelConfigZwaveJsAddNodeGettingDeviceInformation
    }

    @ViewBuilder
    private func searching(at stage: ZWaveJSAddNodeStage) -> some View {
        HAProgressBar(label: FrontendStrings.uiPanelConfigZwaveJsAddNodeSearchingDevices)
        if stage == .searchSmartStartDevice {
            HAAlertView(
                FrontendStrings.uiPanelConfigZwaveJsAddNodeSpecificDeviceTurnOnDeviceDescription,
                title: FrontendStrings.uiPanelConfigZwaveJsAddNodeSpecificDeviceTurnOnDevice,
                alertType: .info
            )
            Text(FrontendStrings.uiPanelConfigZwaveJsAddNodeSpecificDeviceCloseDescription)
            Button(FrontendStrings.uiPanelConfigZwaveJsAddNodeSpecificDeviceAddAnotherZWaveDevice) {
                model.flow.showFirstStep()
            }
            .buttonStyle(.haCompact(appearance: .plain))
        } else {
            Text(FrontendStrings.uiPanelConfigZwaveJsAddNodeFollowDeviceInstructions)
        }
        if stage == .searchDevices {
            Button(FrontendStrings.uiPanelConfigZwaveJsAddNodeSecurityOptions) {
                model.chooseSecurity()
            }
            .buttonStyle(.haCompact(appearance: .plain))
            if let strategy = model.flow.inclusionStrategy {
                Text(FrontendStrings.format(
                    FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectStrategyInclusionStrategy,
                    ["strategy": ZWaveJSWords.strategyName(strategy)]
                ))
                .haFont(.system(size: 14))
                .foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder
    private var configureDevice: some View {
        HAInput(
            label: FrontendStrings.uiPanelConfigZwaveJsAddNodeConfigureDeviceDeviceName,
            text: $model.name,
            isRequired: true
        )
        HASelect(
            label: FrontendStrings.uiPanelConfigZwaveJsAddNodeConfigureDeviceDeviceArea,
            options: [HASelectOption(id: "", title: "—")]
                + host.context.hass.areas.map { HASelectOption(id: $0.areaId, title: $0.name) },
            selection: $model.areaId
        )
        if model.offersLongRange {
            HARadioGroup(
                label: FrontendStrings.uiPanelConfigZwaveJsAddNodeConfigureDeviceChooseNetworkType,
                options: [
                    HAChoiceOption(
                        id: true,
                        label: "Long Range\n\(FrontendStrings.uiPanelConfigZwaveJsAddNodeConfigureDeviceLongRangeDescription)"
                    ),
                    HAChoiceOption(
                        id: false,
                        label: "\(FrontendStrings.uiPanelConfigZwaveJsAddNodeConfigureDeviceMeshLabel)\n\(FrontendStrings.uiPanelConfigZwaveJsAddNodeConfigureDeviceMeshDescription)"
                    ),
                ],
                selection: Binding(get: { model.longRange }, set: { model.longRange = $0 ?? true })
            )
        }
    }

    // MARK: Actions

    private struct PrimaryAction {
        let title: String
        var isDisabled = false
        let run: () -> Void
    }

    /// `_renderStepActions`.
    private func primaryAction(at stage: ZWaveJSAddNodeStage) -> PrimaryAction? {
        switch stage {
        case .qrCodeInput:
            PrimaryAction(title: FrontendStrings.uiCommonNext, isDisabled: model.code.isEmpty) {
                Task { await model.submitCode() }
            }
        case .chooseSecurityStrategy:
            PrimaryAction(
                title: FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectMethodSearchDevice,
                isDisabled: model.flow.inclusionStrategy == nil
            ) {
                model.search()
            }
        case .configureDevice:
            PrimaryAction(
                title: model.flow.deviceId != nil ? FrontendStrings.uiCommonSave : FrontendStrings
                    .uiPanelConfigZwaveJsAddNodeConfigureDeviceAddDevice,
                isDisabled: model.name.isEmpty
            ) {
                Task { await model.saveDevice() }
            }
        case .validateDSKEnterPIN:
            PrimaryAction(
                title: FrontendStrings.uiPanelConfigZwaveJsAddNodeConfigureDeviceAddDevice,
                isDisabled: !ZWaveJSAddNodeFlow.isCompletePIN(model.pin)
            ) {
                Task { await model.submitPIN() }
            }
        case .addedInsecure:
            PrimaryAction(title: FrontendStrings.uiPanelConfigZwaveJsAddNodeAddedInsecureViewDevice) {
                model.viewDevice()
            }
        case .grantSecurityClasses:
            PrimaryAction(title: FrontendStrings.uiCommonSubmit) {
                Task { await model.grant() }
            }
        default:
            nil
        }
    }
}

#Preview {
    let host = DashboardIntegrationsPreviewFixtures.host()
    return NavigationStack {
        ZWaveJSAddNodeSheet(host: host, entryId: DashboardZWaveJSPreviewFixtures.entryId)
    }
    .environmentObject(host.context)
}
