import HADashboardPanelsKit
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
/// Leaving the sheet stops the inclusion, as closing the frontend's dialog does. The steps and
/// what each message changes are ``ZWaveJSAddNodeFlow``'s.
///
/// Naming the device saves its name and area; the frontend also renames the device's entities to
/// match, which is left to the device's own page.
struct ZWaveJSAddNodeSheet<Host: DashboardIntegrationsHost>: View {
    /// One inclusion: what it was started with.
    private struct Run: Equatable {
        let id: Int
        var provisioningInfo: HADashboardValue?
        var dsk: String?
    }

    @Environment(\.dashboardIntegrationsStrings) private var integrationsStrings
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    private let entryId: String
    private let longRangeSupported: Bool
    private let inclusionOngoing: Bool
    private let isPushed: Bool
    @State private var flow = ZWaveJSAddNodeFlow()
    @State private var run: Run?
    @State private var runs = 0
    @State private var code = ""
    @State private var pin = ""
    @State private var name = ""
    @State private var areaId = ""
    @State private var longRange = true
    @State private var pushed: String?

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
        self.entryId = entryId
        self.longRangeSupported = longRangeSupported
        self.inclusionOngoing = inclusionOngoing
    }

    private var strings: DashboardZWaveJSStrings {
        integrationsStrings.zwaveJS
    }

    var body: some View {
        IntegrationPageScroll {
            content
        }
        .dashboardBottomButtons {
            if let action = primaryAction {
                Button(action: action.run) {
                    Text(action.title)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.primaryButton)
                .disabled(action.isDisabled)
            }
        }
        .navigationTitle(strings.addNodeTitle(for: flow.stage))
        .navigationBarTitleDisplayMode(.inline)
        // Between the steps the page has its own way back.
        .navigationBarBackButtonHidden(isPushed && goesBack)
        .toolbar {
            if goesBack {
                ToolbarItem(placement: .cancellationAction) {
                    Button(integrationsStrings.back) {
                        back()
                    }
                }
            } else if !isPushed {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                }
            }
        }
        .interactiveDismissDisabled(flow.stage.preventsClose)
        .integrationPush($pushed) { _ in dismiss() }
        .task {
            await begin()
        }
        .task(id: run) {
            await follow()
        }
        .onDisappear {
            if run != nil {
                stopInclusion()
            }
        }
    }

    /// Whether the stage goes back to the one before it rather than out of the page.
    private var goesBack: Bool {
        !flow.closesFromBar && ZWaveJSAddNodeStage.backButtonStages.contains(flow.stage)
    }

    // MARK: Steps

    @ViewBuilder
    private var content: some View {
        switch flow.stage {
        case .selectMethod, .selectOtherMethod, .qrScan:
            HAGroupedList {
                HAListItemButton(
                    headline: strings.addNodeSelectMethodQrCodeWebcam,
                    supportingText: strings.addNodeSelectMethodQrCodeWebcamDescription,
                    icon: .qrcodeScanIcon
                ) {
                    // The camera is the app's: no native version here yet.
                    host.presentUnavailable(strings.addNodeSelectMethodQrCodeWebcam)
                }
                HAListItemButton(
                    headline: strings.addNodeSelectMethodQrCodeManual,
                    supportingText: strings.addNodeSelectMethodQrCodeManualDescription,
                    icon: .keyboardIcon
                ) {
                    code = ""
                    flow.go(to: .qrCodeInput)
                }
                HAListItemButton(
                    headline: strings.addNodeSelectMethodSearchDevice,
                    supportingText: strings.addNodeSelectMethodSearchDeviceDescription,
                    icon: .magnifyIcon
                ) {
                    startInclusion()
                }
            }
        case .qrCodeInput:
            Text(strings.addNodeQrManualText)
            HAInput(label: strings.addNodeQrManualPlaceholder, text: $code, isRequired: true, keepsCase: true)
        case .searchDevices, .searchSmartStartDevice, .searchS2Device:
            searching
        case .chooseSecurityStrategy:
            HARadioGroup(
                label: strings.addNodeSelectStrategyTitle,
                options: [
                    strategyOption(
                        .default,
                        strings.addNodeSelectStrategyDefaultLabel,
                        strings.addNodeSelectStrategyDefaultDescription
                    ),
                    strategyOption(
                        .securityS0,
                        strings.addNodeSelectStrategyS0Label,
                        strings.addNodeSelectStrategyS0Description
                    ),
                    strategyOption(
                        .insecure,
                        strings.addNodeSelectStrategyInsecureLabel,
                        strings.addNodeSelectStrategyInsecureDescription
                    ),
                ],
                selection: Binding(get: { flow.inclusionStrategy?.rawValue }, set: {
                    flow.inclusionStrategy = $0.flatMap(ZWaveJSInclusionStrategy.init(rawValue:))
                })
            )
        case .configureDevice:
            configureDevice
        case .validateDSKEnterPIN:
            if let error = flow.error {
                HAAlertView(error, alertType: .error)
            }
            Text(strings.addNodeValidateDskPinText)
            HAInput(label: strings.addNodeValidateDskPinPlaceholder, text: $pin, isRequired: true, type: .number)
            if let dsk = flow.dsk {
                HACodeText(dsk)
            }
        case .interviewing, .waitingForDevice, .renameDevice:
            HAProgressBar(
                value: flow.stage == .interviewing ? flow.interviewProgress.map { $0 / 100 } : nil,
                label: loadingText
            )
            Text(loadingText)
                .frame(maxWidth: .infinity)
        case .addedInsecure:
            HAAlertView(
                [
                    flow.lowSecurityReason.flatMap(strings.lowSecurityReason),
                    strings.addNodeAddedInsecureAddedInsecurelyText(flow.deviceName),
                    strings.addNodeAddedInsecureTryAgainText,
                ].compactMap { $0 }.joined(separator: "\n\n"),
                alertType: .warning
            )
        case .grantSecurityClasses:
            if let error = flow.error {
                HAAlertView(error, alertType: .error)
            }
            HACheckboxList(
                label: strings.addNodeGrantSecurityClassesDescription,
                options: flow.requestedSecurityClasses.map { HAChoiceOption(
                    id: $0.rawValue,
                    label: strings.securityClass($0)
                ) },
                selection: Binding(
                    get: { flow.selectedSecurityClasses.map(\.rawValue) },
                    set: { flow.selectedSecurityClasses = $0.map { ZWaveJSSecurityClass(number: $0) } }
                )
            )
        case .failed, .timedOut:
            HAAlertView(
                flow.error ?? strings.addNodeCheckLogs,
                title: strings.addNodeInclusionFailed,
                alertType: .error
            )
            if let deviceId = flow.deviceId {
                Button(strings.addNodeAddedInsecureViewDevice) {
                    pushed = "/config/devices/device/\(deviceId)"
                }
                .buttonStyle(.haCompact(appearance: .plain))
            }
        case .loading:
            HAProgressBar(label: strings.addNodeTitle)
        }
    }

    private func strategyOption(
        _ strategy: ZWaveJSInclusionStrategy,
        _ label: String,
        _ description: String
    ) -> HAChoiceOption<Int> {
        HAChoiceOption(id: strategy.rawValue, label: "\(label)\n\(description)")
    }

    private var loadingText: String {
        flow.stage == .renameDevice ? strings.addNodeSavingDevice : strings.addNodeGettingDeviceInformation
    }

    @ViewBuilder
    private var searching: some View {
        HAProgressBar(label: strings.addNodeSearchingDevices)
        if flow.stage == .searchSmartStartDevice {
            HAAlertView(
                strings.addNodeSpecificDeviceTurnOnDeviceDescription,
                title: strings.addNodeSpecificDeviceTurnOnDevice,
                alertType: .info
            )
            Text(strings.addNodeSpecificDeviceCloseDescription)
            Button(strings.addNodeSpecificDeviceAddAnotherZWaveDevice) {
                flow.showFirstStep()
            }
            .buttonStyle(.haCompact(appearance: .plain))
        } else {
            Text(strings.addNodeFollowDeviceInstructions)
        }
        if flow.stage == .searchDevices {
            Button(strings.addNodeSecurityOptions) {
                stopInclusion()
                flow.go(to: .chooseSecurityStrategy)
            }
            .buttonStyle(.haCompact(appearance: .plain))
            if let strategy = flow.inclusionStrategy {
                Text(strings.addNodeSelectStrategyInclusionStrategy(strings.strategyName(strategy)))
                    .haFont(.system(size: 14))
                    .foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder
    private var configureDevice: some View {
        HAInput(label: strings.addNodeConfigureDeviceDeviceName, text: $name, isRequired: true)
        HASelect(
            label: strings.addNodeConfigureDeviceDeviceArea,
            options: [HASelectOption(id: "", title: "—")]
                + host.context.hass.areas.map { HASelectOption(id: $0.areaId, title: $0.name) },
            selection: $areaId
        )
        if offersLongRange {
            HARadioGroup(
                label: strings.addNodeConfigureDeviceChooseNetworkType,
                options: [
                    HAChoiceOption(
                        id: true,
                        label: "Long Range\n\(strings.addNodeConfigureDeviceLongRangeDescription)"
                    ),
                    HAChoiceOption(
                        id: false,
                        label: "\(strings.addNodeConfigureDeviceMeshLabel)\n\(strings.addNodeConfigureDeviceMeshDescription)"
                    ),
                ],
                selection: Binding(get: { longRange }, set: { longRange = $0 ?? true })
            )
        }
    }

    /// Whether the network type is asked: the device's code says it supports Long Range, and the
    /// controller does too.
    private var offersLongRange: Bool {
        let protocols = flow.provisioningInfo?["supportedProtocols"]?.arrayValue?.compactMap(\.intValue) ?? []
        return longRangeSupported && protocols.contains(ZWaveJSProtocol.zwaveLongRange.rawValue)
    }

    // MARK: Actions

    private struct PrimaryAction {
        let title: String
        var isDisabled = false
        let run: () -> Void
    }

    /// `_renderStepActions`.
    private var primaryAction: PrimaryAction? {
        switch flow.stage {
        case .qrCodeInput:
            PrimaryAction(title: integrationsStrings.next, isDisabled: code.isEmpty) {
                Task { await submitCode() }
            }
        case .chooseSecurityStrategy:
            PrimaryAction(title: strings.addNodeSelectMethodSearchDevice, isDisabled: flow.inclusionStrategy == nil) {
                startInclusion()
            }
        case .configureDevice:
            PrimaryAction(
                title: flow.deviceId != nil ? integrationsStrings.save : strings.addNodeConfigureDeviceAddDevice,
                isDisabled: name.isEmpty
            ) {
                Task { await saveDevice() }
            }
        case .validateDSKEnterPIN:
            PrimaryAction(
                title: strings.addNodeConfigureDeviceAddDevice,
                isDisabled: !ZWaveJSAddNodeFlow.isCompletePIN(pin)
            ) {
                Task { await submitPIN() }
            }
        case .addedInsecure:
            PrimaryAction(title: strings.addNodeAddedInsecureViewDevice) {
                viewDevice()
            }
        case .grantSecurityClasses:
            PrimaryAction(title: integrationsStrings.submit) {
                Task { await grant() }
            }
        default:
            nil
        }
    }

    private func back() {
        if flow.stage == .searchDevices {
            stopInclusion()
        }
        if flow.back() {
            startInclusion()
        }
    }

    private func begin() async {
        if case let .success(value) = await host.integrations(.zwaveJS(.supportsFeature(
            entryId: entryId,
            feature: .smartStart
        ))) {
            flow.supportsSmartStart = value["supported"]?.boolValue ?? false
        }
        if inclusionOngoing || flow.showFirstStep() {
            startInclusion()
        }
    }

    private func startInclusion(provisioningInfo: HADashboardValue? = nil, dsk: String? = nil) {
        flow.startInclusion()
        runs += 1
        run = Run(id: runs, provisioningInfo: provisioningInfo, dsk: dsk)
    }

    /// `_unsubscribeAddZwaveNode`: the subscription is let go, and the inclusion stopped.
    private func stopInclusion() {
        let requests = flow.stopRequests(entryId: entryId)
        run = nil
        Task {
            for request in requests {
                _ = await host.integrations(.zwaveJS(request))
            }
        }
    }

    /// Follows one inclusion over its subscription, searching for five minutes at most. Once a device
    /// is found its interview takes as long as it needs.
    private func follow() async {
        guard let run else {
            return
        }
        let events = host.integrationsEvents(.zwaveJS(.addNode(
            entryId: entryId,
            inclusionStrategy: flow.inclusionStrategy ?? .default,
            qrProvisioningInformation: run.provisioningInfo,
            dsk: run.dsk
        )))
        let isS2Device = run.provisioningInfo != nil || run.dsk != nil
        let search = Task { try await Task.sleep(for: .seconds(ZWaveJSAddNodeFlow.timeoutMinutes * 60)) }
        var outcome = Outcome.closed
        await withTaskGroup(of: Outcome?.self) { group in
            group.addTask { @MainActor in
                for await message in events {
                    for effect in flow.handle(message, isS2Device: isS2Device) {
                        switch effect {
                        case let .grantSecurityClasses(classes, clientSideAuth):
                            _ = await host.integrations(.zwaveJS(.grantSecurityClasses(
                                entryId: entryId,
                                securityClasses: classes,
                                clientSideAuth: clientSideAuth
                            )))
                        case .unsubscribe:
                            return .unsubscribed
                        case .cancelTimeout:
                            search.cancel()
                        }
                    }
                }
                return .closed
            }
            group.addTask {
                // Nothing when the search ended before its time was up.
                await (try? search.value).map { .timedOut }
            }
            for await ended in group {
                if let ended {
                    outcome = ended
                    break
                }
            }
            search.cancel()
            group.cancelAll()
        }
        guard !Task.isCancelled else {
            return
        }
        switch outcome {
        case .unsubscribed:
            if flow.stage == .configureDevice {
                name = flow.deviceName
            }
            stopInclusion()
        case .timedOut:
            stopInclusion()
            flow.fail(strings.addNodeTimeoutError(String(ZWaveJSAddNodeFlow.timeoutMinutes)))
        case .closed:
            // The server closed or refused the subscription without saying how it ended.
            if flow.stage == .loading || flow.stage == .searchDevices || flow.stage == .searchS2Device {
                self.run = nil
                flow.fail(nil)
            }
        }
    }

    private enum Outcome {
        case unsubscribed
        case timedOut
        case closed
    }

    /// `_qrCodeScanned` for a code that was typed: a code that is only a key starts an S2
    /// inclusion; a SmartStart code is parsed, the device looked up for its name, and then it is
    /// either provisioned (version 1) or included with S2 (version 0).
    private func submitCode() async {
        guard ZWaveJSAddNodeFlow.isValidQRCode(code) else {
            flow.fail(strings.addNodeQrInvalidCode(code))
            return
        }
        if case let .success(value) = await host.integrations(.zwaveJS(.tryParseDSKFromQRCode(
            entryId: entryId,
            qrCodeString: code
        ))),
            let dsk = value.stringValue, !dsk.isEmpty {
            flow.inclusionStrategy = .securityS2
            startInclusion(dsk: dsk)
            return
        }
        let info: HADashboardValue
        switch await host.integrations(.zwaveJS(.parseQRCode(entryId: entryId, qrCodeString: code))) {
        case let .success(value): info = value
        case let .failure(failure):
            flow.fail(failure.message)
            return
        }
        flow.provisioningInfo = info
        flow.deviceName = ""
        if let manufacturerId = info["manufacturerId"]?.intValue, let productType = info["productType"]?.intValue,
           let productId = info["productId"]?.intValue,
           case let .success(device) = await host.integrations(.zwaveJS(.lookupDevice(
               entryId: entryId,
               manufacturerId: manufacturerId,
               productType: productType,
               productId: productId,
               applicationVersion: info["applicationVersion"]?.stringValue
           ))) {
            flow.deviceName = device["description"]?.stringValue ?? ""
        }
        switch info["version"]?.intValue {
        case 1:
            name = flow.deviceName
            flow.go(to: .configureDevice)
        case 0:
            flow.inclusionStrategy = .securityS2
            startInclusion(provisioningInfo: info)
        default:
            flow.fail(strings.addNodeQrUnsupportedCode(code))
        }
    }

    private func submitPIN() async {
        flow.waitForDevice()
        if case let .failure(failure) = await host.integrations(.zwaveJS(.validateDSKAndEnterPIN(
            entryId: entryId,
            pin: pin
        ))) {
            flow.refused(failure.message, at: .validateDSKEnterPIN)
        }
    }

    private func grant() async {
        let classes = flow.selectedSecurityClasses
        flow.waitForDevice()
        let request = ZWaveJSServerRequest.grantSecurityClasses(
            entryId: entryId,
            securityClasses: classes,
            clientSideAuth: nil
        )
        if case let .failure(failure) = await host.integrations(.zwaveJS(request)) {
            flow.refused(failure.message, at: .grantSecurityClasses)
        }
    }

    /// `_saveDevice`: a SmartStart device is provisioned with its name, area and network type and
    /// then waited for; an included device is given its name and area.
    private func saveDevice() async {
        guard let deviceId = flow.deviceId else {
            guard let info = flow.provisioningInfo else {
                return
            }
            flow.go(to: .loading)
            let request = ZWaveJSServerRequest.provisionSmartStartNode(
                entryId: entryId,
                qrProvisioningInformation: info
                    .merging(["status": .number(Double(ZWaveJSProvisioningEntryStatus.active.rawValue))]),
                protocol: offersLongRange ? (longRange ? .zwaveLongRange : .zwave) : nil,
                deviceName: name,
                areaId: areaId.isEmpty ? nil : areaId
            )
            switch await host.integrations(.zwaveJS(request)) {
            case let .success(value): flow.provisioned(deviceId: value.stringValue)
            case let .failure(failure): flow.fail(failure.message)
            }
            return
        }
        flow.go(to: .renameDevice)
        if name != flow.deviceName || !areaId.isEmpty {
            let request = IntegrationsCommonServerRequest.updateDevice(
                deviceId: deviceId,
                nameByUser: name,
                areaId: areaId.isEmpty ? nil : areaId
            )
            if case .failure = await host.integrations(.common(request)) {
                flow.fail(strings.addNodeConfigureDeviceSaveDeviceFailed)
                return
            }
        }
        flow.deviceName = name
        if flow.deviceSaved() {
            viewDevice()
        }
    }

    /// `_navigateToDevice`: to the device's page when the registry has it, else the sheet closes.
    private func viewDevice() {
        if let deviceId = flow.deviceId {
            pushed = "/config/devices/device/\(deviceId)"
        } else {
            dismiss()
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
