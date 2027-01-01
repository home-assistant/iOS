import Foundation
import HADashboardPanelsKit
import Shared

/// What the dialog that adds a Z-Wave device does (`dialog-zwave_js-add-node`): it starts an inclusion
/// and follows it over its subscription, for five minutes at most, answers what the controller asks,
/// provisions a device known by its code, and saves what the user calls it and where it is. The steps
/// and what each message changes are ``ZWaveJSAddNodeFlow``'s; which of them are pages over one another
/// is ``path``.
@MainActor
final class ZWaveJSAddNodeModel: ObservableObject {
    /// One inclusion: what it was started with.
    private struct Run: Equatable {
        let id: Int
        var provisioningInfo: HADashboardValue?
        var dsk: String?
    }

    @Published var flow = ZWaveJSAddNodeFlow() {
        didSet {
            if flow.stage != oldValue.stage {
                stageChanged()
            }
        }
    }

    /// The pages on the stack, by what they are about.
    @Published private(set) var path = StepPath(ZWaveJSAddNodePage.search)
    @Published var code = ""
    @Published var pin = ""
    @Published var name = ""
    @Published var areaId = ""
    @Published var longRange = true
    /// The address of the added device's page, once it is to be shown.
    @Published var devicePage: String?
    /// Whether the dialog is over, with no page to show.
    @Published private(set) var isLeft = false

    /// The stage each page was last at, for the ones the flow is not on.
    private var stages: [ZWaveJSAddNodePage: ZWaveJSAddNodeStage] = [.search: .loading]
    private let host: any DashboardIntegrationsHost
    private let entryId: String
    private let longRangeSupported: Bool
    private let inclusionOngoing: Bool
    private var run: Run?
    private var runs = 0
    private var following: Task<Void, Never>?
    private var hasBegun = false
    private var isReadingCode = false

    init(
        host: any DashboardIntegrationsHost,
        entryId: String,
        longRangeSupported: Bool,
        inclusionOngoing: Bool
    ) {
        self.host = host
        self.entryId = entryId
        self.longRangeSupported = longRangeSupported
        self.inclusionOngoing = inclusionOngoing
    }

    // MARK: The pages

    /// What the page at a place shows.
    func stage(at index: Int) -> ZWaveJSAddNodeStage {
        let page = path.step(at: index)
        return page == path.last && index >= path.count - 1 && page == ZWaveJSAddNodePage(flow.stage)
            ? flow.stage
            : stages[page] ?? flow.stage
    }

    private func stageChanged() {
        let page = ZWaveJSAddNodePage(flow.stage)
        stages[page] = flow.stage
        guard page != path.last else {
            return
        }
        if page == .configure {
            // With the page that asks for it, and not after: the user may be typing another by then.
            name = flow.deviceName
        }
        if page == .methods, path.steps == [.search] {
            // What was waited for before there was anything to show.
            path = StepPath(page)
        } else if page == .progress {
            path.push(page)
        } else {
            path.go(to: page)
        }
    }

    /// Whether the page the flow is on goes back to the one before. What the controller is doing with a
    /// device it found, or asks of it, does not: leaving the dialog stops it.
    var canGoBack: Bool {
        switch path.last {
        case .code, .strategy: true
        case .search: run != nil
        case .configure: flow.deviceId == nil
        // A code that was refused can be corrected.
        case .failed: path.steps.dropLast().last == .code
        case .methods, .pin, .classes, .progress, .insecure: false
        }
    }

    /// The user went back, and so many pages are left. A search that is left is stopped, and one that is
    /// gone back to starts again.
    func goBack(to count: Int) {
        if run != nil {
            stopInclusion()
        }
        path.goBack(to: count)
        switch path.last {
        case .search:
            flow.inclusionStrategy = nil
            startInclusion()
        case .code:
            // The strategy was the code's.
            flow.inclusionStrategy = nil
            flow.go(to: .qrCodeInput)
        case .methods, .strategy, .configure, .pin, .classes, .progress, .insecure, .failed:
            flow.go(to: stages[path.last] ?? .selectMethod)
        }
    }

    func typeCode() {
        code = ""
        flow.go(to: .qrCodeInput)
    }

    func chooseSecurity() {
        guard path.last == .search else {
            return
        }
        stopInclusion()
        flow.go(to: .chooseSecurityStrategy)
    }

    /// The dialog is gone: what it started is stopped.
    func stop() {
        if run != nil {
            stopInclusion()
        }
    }

    // MARK: The inclusion

    func begin() async {
        guard !hasBegun else {
            return
        }
        hasBegun = true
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

    // A page's button can be pressed again while the next page slides in over it, which each of these takes
    // for nothing.

    /// Searches for a device from a page that offers to.
    func search() {
        guard path.last == .methods || path.last == .strategy else {
            return
        }
        startInclusion()
    }

    private func startInclusion(provisioningInfo: HADashboardValue? = nil, dsk: String? = nil) {
        flow.startInclusion()
        following?.cancel()
        runs += 1
        let run = Run(id: runs, provisioningInfo: provisioningInfo, dsk: dsk)
        self.run = run
        following = Task { await follow(run) }
    }

    /// `_unsubscribeAddZwaveNode`: the subscription is let go, and the inclusion stopped.
    private func stopInclusion() {
        let requests = flow.stopRequests(entryId: entryId)
        run = nil
        following?.cancel()
        following = nil
        Task { [host] in
            for request in requests {
                _ = await host.integrations(.zwaveJS(request))
            }
        }
    }

    /// Follows one inclusion over its subscription, searching for five minutes at most. Once a device
    /// is found its interview takes as long as it needs.
    private func follow(_ run: Run) async {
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
            group.addTask { @MainActor [self] in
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
        guard !Task.isCancelled, self.run == run else {
            return
        }
        switch outcome {
        case .unsubscribed:
            stopInclusion()
        case .timedOut:
            stopInclusion()
            flow.fail(FrontendStrings.format(
                FrontendStrings.uiPanelConfigZwaveJsAddNodeTimeoutError,
                ["minutes": String(ZWaveJSAddNodeFlow.timeoutMinutes)]
            ))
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
    func submitCode() async {
        guard path.last == .code, !isReadingCode else {
            return
        }
        isReadingCode = true
        defer { isReadingCode = false }
        guard ZWaveJSAddNodeFlow.isValidQRCode(code) else {
            flow.fail(FrontendStrings.format(FrontendStrings.uiPanelConfigZwaveJsAddNodeQrInvalidCode, ["code": code]))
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
            flow.go(to: .configureDevice)
        case 0:
            flow.inclusionStrategy = .securityS2
            startInclusion(provisioningInfo: info)
        default:
            flow.fail(FrontendStrings.format(
                FrontendStrings.uiPanelConfigZwaveJsAddNodeQrUnsupportedCode,
                ["code": code]
            ))
        }
    }

    func submitPIN() async {
        guard flow.stage == .validateDSKEnterPIN else {
            return
        }
        flow.waitForDevice()
        if case let .failure(failure) = await host.integrations(.zwaveJS(.validateDSKAndEnterPIN(
            entryId: entryId,
            pin: pin
        ))) {
            flow.refused(failure.message, at: .validateDSKEnterPIN)
        }
    }

    func grant() async {
        guard flow.stage == .grantSecurityClasses else {
            return
        }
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
    func saveDevice() async {
        guard flow.stage == .configureDevice else {
            return
        }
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
                flow.fail(FrontendStrings.uiPanelConfigZwaveJsAddNodeConfigureDeviceSaveDeviceFailed)
                return
            }
        }
        flow.deviceName = name
        if flow.deviceSaved() {
            viewDevice()
        }
    }

    /// `_navigateToDevice`: to the device's page when the registry has it, else the sheet closes.
    func viewDevice() {
        if let deviceId = flow.deviceId {
            devicePage = RegistriesRoute.device(deviceId: deviceId).address
        } else {
            isLeft = true
        }
    }

    /// Whether the network type is asked: the device's code says it supports Long Range, and the
    /// controller does too.
    var offersLongRange: Bool {
        let protocols = flow.provisioningInfo?["supportedProtocols"]?.arrayValue?.compactMap(\.intValue) ?? []
        return longRangeSupported && protocols.contains(ZWaveJSProtocol.zwaveLongRange.rawValue)
    }
}
