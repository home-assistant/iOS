import HADashboardPanelsKit
import Shared
import SwiftUI

/// A Z-Wave device's configuration parameters (`zwave_js-node-config`): what the page is for,
/// the parameters of each endpoint as the device database describes them (a switch, a choice among
/// named values, or a number within its range; one that cannot be written says so), each with its
/// default and how setting it went (accepted, queued until a sleeping device wakes, or what went
/// wrong), the button that resets them all where the device can (after asking, as the frontend
/// asks), and a parameter the database does not know, read and written by its number.
///
/// Changes the device reports while the page is shown come in over their subscription.
struct ZWaveJSNodeConfigPage<Host: DashboardIntegrationsHost>: View {
    /// How setting a parameter went.
    private struct SetResult: Equatable {
        var status: ZWaveJSSetConfigParameterStatus?
        var error: String?
    }

    @Environment(\.haRadii) private var radii
    @ObservedObject private var host: Host
    private let deviceId: String
    @State private var state = DashboardSystemLoadState<[ZWaveJSConfigParameter]>.loading
    @State private var canResetAll = false
    @State private var results: [String: SetResult] = [:]
    @State private var typed: [String: String] = [:]
    @State private var confirmation: IntegrationConfirmation?
    @State private var resetState = HAProgressButtonState.idle
    @State private var customParameter = ""
    @State private var customValue = ""
    @State private var customSize = 1
    @State private var customFormat = 0
    @State private var customError: String?

    init(host: Host, deviceId: String) {
        self.host = host
        self.deviceId = deviceId
    }

    var body: some View {
        Group {
            switch state {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case .failed:
                HAEmptyStateView(
                    icon: .alertCircleOutlineIcon,
                    description: FrontendStrings.uiPanelConfigZwaveJsNodeConfigErrorDeviceNotFound
                ) {}
            case let .loaded(parameters):
                content(parameters)
            }
        }
        .navigationTitle(FrontendStrings.uiPanelConfigZwaveJsNodeConfigHeader)
        .navigationBarTitleDisplayMode(.inline)
        .integrationConfirmation($confirmation)
        .task(id: deviceId) {
            await load()
        }
        .task(id: deviceId) {
            for await message in host.integrationsEvents(.zwaveJS(.configParameterUpdates(deviceId: deviceId))) {
                update(message)
            }
        }
    }

    private func content(_ parameters: [ZWaveJSConfigParameter]) -> some View {
        let endpoints = Dictionary(grouping: parameters) { $0.endpoint ?? 0 }.sorted { $0.key < $1.key }
        return IntegrationPageScroll {
            Text(FrontendStrings.uiPanelConfigZwaveJsNodeConfigIntroduction)
                .haFont(.system(size: 14))
            Text(FrontendStrings.format(
                FrontendStrings.uiPanelConfigZwaveJsNodeConfigAttribution,
                ["device_database": FrontendStrings.uiPanelConfigZwaveJsNodeConfigZwaveJsDeviceDatabase]
            ))
            .haFont(.system(size: 14))
            .foregroundStyle(.secondary)
            ForEach(endpoints, id: \.key) { endpoint, list in
                IntegrationSectionHeader(FrontendStrings.format(
                    FrontendStrings.uiPanelConfigZwaveJsNodeConfigEndpoint,
                    ["endpoint": String(endpoint)]
                ))
                ForEach(list) { parameter in
                    row(parameter)
                }
            }
            if canResetAll {
                IntegrationProgressButton(
                    FrontendStrings.uiPanelConfigZwaveJsNodeConfigResetToDefaultButtonLabel,
                    state: resetState
                ) {
                    confirmation = IntegrationConfirmation(
                        title: FrontendStrings.uiPanelConfigZwaveJsNodeConfigResetToDefaultDialogTitle,
                        text: FrontendStrings.uiPanelConfigZwaveJsNodeConfigResetToDefaultDialogText,
                        confirm: FrontendStrings.uiPanelConfigZwaveJsNodeConfigResetToDefaultDialogReset
                    ) {
                        await resetAll()
                    }
                }
            }
            IntegrationSectionHeader(FrontendStrings.uiPanelConfigZwaveJsNodeConfigCustomConfig)
            Text(FrontendStrings.uiPanelConfigZwaveJsNodeConfigCustomConfigDescription)
                .haFont(.system(size: 14))
                .foregroundStyle(.secondary)
            custom
        }
        .refreshable {
            await load()
        }
    }

    @ViewBuilder
    private func row(_ parameter: ZWaveJSConfigParameter) -> some View {
        let result = results[parameter.id]
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            Text([
                "\(FrontendStrings.uiPanelConfigZwaveJsNodeConfigParameter) \(parameter.property)",
                parameter.bitmaskText.map { "\(FrontendStrings.uiPanelConfigZwaveJsNodeConfigBitmask) \($0)" },
            ].compactMap { $0 }.joined(separator: " · "))
                .haFont(.system(size: 12))
                .foregroundStyle(.secondary)
            if let label = parameter.label, !label.isEmpty {
                Text(label)
                    .haFont(.system(size: 16, weight: .medium))
            }
            if let description = parameter.description, !description.isEmpty {
                Text(description)
                    .haFont(.system(size: 14))
            }
            if let defaultText = parameter.defaultText(
                yes: FrontendStrings.uiCommonYes,
                no: FrontendStrings.uiCommonNo
            ) {
                Text("\(FrontendStrings.uiPanelConfigZwaveJsNodeConfigDefault): \(defaultText)")
                    .haFont(.system(size: 12))
                    .foregroundStyle(.secondary)
            }
            if parameter.isWriteable {
                control(parameter)
            } else {
                Text(parameter.value.map { parameter.label(of: $0) ?? String($0) } ?? "")
                Text(FrontendStrings.uiPanelConfigZwaveJsNodeConfigParameterIsReadOnly)
                    .haFont(.system(size: 12))
                    .foregroundStyle(.secondary)
            }
            if let status = result?.status {
                HAAlertView(
                    [resultText(status), result?.error].compactMap { $0 }.joined(separator: "\n"),
                    alertType: status == .accepted ? .success : (status == .queued ? .info : .error)
                )
            }
        }
        .padding(DesignSystem.Spaces.oneAndHalf)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Color.haCardBackground,
            in: RoundedRectangle(cornerRadius: radii(DesignSystem.CornerRadius.oneAndHalf))
        )
        .overlay {
            RoundedRectangle(cornerRadius: radii(DesignSystem.CornerRadius.oneAndHalf))
                .strokeBorder(Color.haDivider, lineWidth: 1)
        }
    }

    @ViewBuilder
    private func control(_ parameter: ZWaveJSConfigParameter) -> some View {
        switch parameter.control {
        case .toggle:
            Toggle(parameter.label ?? "", isOn: Binding(
                get: { parameter.value == 1 },
                set: { set(parameter, to: $0 ? 1 : 0) }
            ))
            .labelsHidden()
            .toggleStyle(.haSwitch)
        case let .select(states), let .picker(states):
            HASelect(
                label: parameter.label ?? FrontendStrings.uiPanelConfigZwaveJsNodeConfigValue,
                options: states.map { HASelectOption(id: $0.value, title: $0.label) },
                selection: Binding(get: { parameter.value ?? Int.min }, set: { set(parameter, to: $0) })
            )
        case .manualEntry, .text:
            HAInput(
                label: parameter.label ?? FrontendStrings.uiPanelConfigZwaveJsNodeConfigValue,
                text: Binding(
                    get: { typed[parameter.id] ?? parameter.value.map(String.init) ?? "" },
                    set: { typed[parameter.id] = $0 }
                ),
                suffix: parameter.unit,
                type: .number
            )
            .onSubmit {
                submit(parameter)
            }
            if let min = parameter.min, let max = parameter.max {
                HAInputHelperText(FrontendStrings.format(
                    FrontendStrings.uiPanelConfigZwaveJsNodeConfigBetweenMinMax,
                    ["min": String(min), "max": String(max)]
                ))
            }
            if typed[parameter.id] != nil {
                Button(FrontendStrings.uiPanelConfigZwaveJsNodeConfigSetValue) {
                    submit(parameter)
                }
                .buttonStyle(.haCompact(appearance: .plain))
            }
        }
    }

    @ViewBuilder
    private var custom: some View {
        if let customError {
            HAAlertView(customError, alertType: .error)
        }
        HAInput(label: FrontendStrings.uiPanelConfigZwaveJsNodeConfigParameter, text: $customParameter, type: .number)
        HASelect(
            label: FrontendStrings.uiPanelConfigZwaveJsNodeConfigSize,
            options: [1, 2, 4].map { HASelectOption(id: $0, title: String($0)) },
            selection: $customSize
        )
        HAInput(label: FrontendStrings.uiPanelConfigZwaveJsNodeConfigValue, text: $customValue, type: .number)
        HASelect(
            label: FrontendStrings.uiPanelConfigZwaveJsNodeConfigFormat,
            options: [
                HASelectOption(id: 0, title: FrontendStrings.uiPanelConfigZwaveJsNodeConfigSigned),
                HASelectOption(id: 1, title: FrontendStrings.uiPanelConfigZwaveJsNodeConfigUnsigned),
                HASelectOption(id: 2, title: FrontendStrings.uiPanelConfigZwaveJsNodeConfigEnumerated),
                HASelectOption(id: 3, title: FrontendStrings.uiPanelConfigZwaveJsNodeConfigBitfield),
            ],
            selection: $customFormat
        )
        HStack(spacing: DesignSystem.Spaces.one) {
            Spacer(minLength: .zero)
            Button(FrontendStrings.uiPanelConfigZwaveJsNodeConfigGetValue) {
                Task { await getCustom() }
            }
            .buttonStyle(.haCompact(appearance: .plain))
            Button(FrontendStrings.uiPanelConfigZwaveJsNodeConfigSetValue) {
                Task { await setCustom() }
            }
            .buttonStyle(.haCompact())
        }
    }

    private func resultText(_ status: ZWaveJSSetConfigParameterStatus) -> String {
        switch status {
        case .accepted: FrontendStrings.uiPanelConfigZwaveJsNodeConfigSetParamAccepted
        case .queued: FrontendStrings.uiPanelConfigZwaveJsNodeConfigSetParamQueued
        case .unknown: FrontendStrings.uiPanelConfigZwaveJsNodeConfigSetParamError
        }
    }

    /// `_numericInputChanged`: what was typed is checked against the parameter before it is sent.
    private func submit(_ parameter: ZWaveJSConfigParameter) {
        switch parameter.entry(typed[parameter.id] ?? "") {
        case .unchanged:
            typed[parameter.id] = nil
            results[parameter.id] = nil
        case let .value(value):
            typed[parameter.id] = nil
            set(parameter, to: value)
        case .notNumeric:
            results[parameter.id] = SetResult(
                status: .unknown,
                error: FrontendStrings.uiPanelConfigZwaveJsNodeConfigErrorNotNumeric
            )
        case let .notInRange(min, max):
            results[parameter.id] = SetResult(
                status: .unknown,
                error: FrontendStrings.format(
                    FrontendStrings.uiPanelConfigZwaveJsNodeConfigErrorNotInRange,
                    ["min": min.map(String.init) ?? "", "max": max.map(String.init) ?? ""]
                )
            )
        }
    }

    /// `_updateConfigParameter`: the value is shown at once, and the server says whether the
    /// device took it or will when it wakes.
    private func set(_ parameter: ZWaveJSConfigParameter, to value: Int) {
        Task {
            switch await host.integrations(.zwaveJS(parameter.setRequest(deviceId: deviceId, value: value))) {
            case let .success(answer):
                results[parameter.id] =
                    SetResult(status: ZWaveJSSetConfigParameterStatus(name: answer["status"]?.stringValue))
                change(parameter.id, to: value)
            case let .failure(failure):
                results[parameter.id] = SetResult(status: .unknown, error: failure.message)
            }
        }
    }

    private func change(_ id: String, to value: Int) {
        guard var parameters = state.value, let index = parameters.firstIndex(where: { $0.id == id }) else {
            return
        }
        parameters[index].value = value
        state = .loaded(parameters)
    }

    /// A change the device reported: a queued change is now accepted, and an error no longer
    /// applies once the value changed.
    private func update(_ message: HADashboardValue) {
        guard let id = message["id"]?.stringValue, let value = message["value"]?.intValue,
              let current = state.value?.first(where: { $0.id == id }) else {
            return
        }
        if results[id]?.status == .queued {
            results[id] = SetResult(status: .accepted)
        } else if results[id]?.status == .unknown, current.value != value {
            results[id] = nil
        }
        change(id, to: value)
    }

    private func load() async {
        switch await host.integrations(.zwaveJS(.configParameters(deviceId: deviceId))) {
        case let .success(value):
            state = .loaded(ZWaveJSConfigParameter.byEndpoint(from: value).flatMap(\.parameters))
        case let .failure(failure):
            if state.value == nil {
                state = .failed(failure.message)
            }
            return
        }
        if case let .success(value) = await host.integrations(.zwaveJS(.nodeCapabilities(deviceId: deviceId))) {
            canResetAll = ZWaveJSConfigParameter
                .canResetAll(capabilities: ZWaveJSEndpointCapability.byEndpoint(from: value))
        }
    }

    private func resetAll() async {
        resetState = .inProgress
        switch await host.integrations(.zwaveJS(ZWaveJSConfigParameter.resetAllRequest(deviceId: deviceId))) {
        case .success:
            resetState = .success
            await load()
        case .failure:
            resetState = .failure
        }
        try? await Task.sleep(for: .seconds(2))
        resetState = .idle
    }

    private func getCustom() async {
        guard let parameter = Int(customParameter) else {
            customError = FrontendStrings.format(
                FrontendStrings.uiPanelConfigZwaveJsNodeConfigErrorRequired,
                ["entity": FrontendStrings.uiPanelConfigZwaveJsNodeConfigParameter]
            )
            return
        }
        customError = nil
        switch await host.integrations(.zwaveJS(.rawConfigParameter(deviceId: deviceId, property: parameter))) {
        case let .success(value):
            customValue = value["value"]?.stringValue ?? ""
        case let .failure(failure):
            customError = failure.message
        }
    }

    private func setCustom() async {
        guard let parameter = Int(customParameter) else {
            customError = FrontendStrings.format(
                FrontendStrings.uiPanelConfigZwaveJsNodeConfigErrorRequired,
                ["entity": FrontendStrings.uiPanelConfigZwaveJsNodeConfigParameter]
            )
            return
        }
        guard let value = Int(customValue) else {
            customError = FrontendStrings.format(
                FrontendStrings.uiPanelConfigZwaveJsNodeConfigErrorRequired,
                ["entity": FrontendStrings.uiPanelConfigZwaveJsNodeConfigValue]
            )
            return
        }
        customError = nil
        let request = ZWaveJSServerRequest.setRawConfigParameter(
            deviceId: deviceId,
            property: parameter,
            value: value,
            valueSize: customSize,
            valueFormat: customFormat
        )
        if case let .failure(failure) = await host.integrations(.zwaveJS(request)) {
            customError = failure.message
        }
    }
}

#Preview {
    NavigationStack {
        ZWaveJSNodeConfigPage(host: DashboardIntegrationsPreviewFixtures.host(), deviceId: "zwave-5")
    }
}
