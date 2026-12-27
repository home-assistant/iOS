import HADashboardPanelsKit
import SwiftUI

/// The options of the Zigbee integration (`zha-options-page`): identify on join, the lights'
/// transition time and how they fade, whether a group assumes its members' state, after how long
/// a mains-powered and a battery-powered device is unavailable (one of the named times, or a
/// custom number of seconds), and whether mains-powered devices are polled at startup. The button
/// saves the whole configuration, every section with it, as the frontend does.
struct ZHAOptionsPage<Host: DashboardIntegrationsHost>: View {
    @Environment(\.dashboardIntegrationsStrings) private var integrationsStrings
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<ZHAConfiguration>.loading
    @State private var customMains = false
    @State private var customBattery = false
    @State private var saveState = HAProgressButtonState.idle

    init(host: Host) {
        self.host = host
    }

    private var strings: DashboardZHAStrings {
        integrationsStrings.zha
    }

    var body: some View {
        Group {
            switch state {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            case .loaded:
                IntegrationPageScroll {
                    HAGroupedList {
                        toggle(
                            .enableIdentifyOnJoin,
                            strings.configurationPageEnableIdentifyOnJoinLabel,
                            strings.configurationPageEnableIdentifyOnJoinDescription
                        )
                        ZHAActionRow(
                            headline: strings.configurationPageDefaultLightTransitionLabel,
                            supportingText: strings.configurationPageDefaultLightTransitionDescription
                        ) {
                            seconds(.defaultLightTransition)
                        }
                        toggle(
                            .enhancedLightTransition,
                            strings.configurationPageEnhancedLightTransitionLabel,
                            strings.configurationPageEnhancedLightTransitionDescription
                        )
                        toggle(
                            .lightTransitioningFlag,
                            strings.configurationPageLightTransitioningFlagLabel,
                            strings.configurationPageLightTransitioningFlagDescription
                        )
                        toggle(
                            .groupMembersAssumeState,
                            strings.configurationPageGroupMembersAssumeStateLabel,
                            strings.configurationPageGroupMembersAssumeStateDescription
                        )
                        timeout(
                            .considerUnavailableMains,
                            strings.configurationPageConsiderUnavailableMainsLabel,
                            strings.configurationPageConsiderUnavailableMainsDescription,
                            isCustom: $customMains
                        )
                        timeout(
                            .considerUnavailableBattery,
                            strings.configurationPageConsiderUnavailableBatteryLabel,
                            strings.configurationPageConsiderUnavailableBatteryDescription,
                            isCustom: $customBattery
                        )
                        toggle(
                            .enableMainsStartupPolling,
                            strings.configurationPageEnableMainsStartupPollingLabel,
                            strings.configurationPageEnableMainsStartupPollingDescription
                        )
                    }
                }
                .dashboardBottomButtons {
                    HAProgressButton(strings.configurationPageUpdateButton, state: saveState) {
                        Task {
                            await save()
                        }
                    }
                    .disabled(saveState == .inProgress)
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .navigationTitle(strings.configurationPageOptionsTitle)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await load()
        }
    }

    private func toggle(_ option: ZHAOption, _ label: String, _ description: String) -> some View {
        IntegrationSwitchRow(headline: label, supportingText: description, isOn: Binding(
            get: { state.value?.bool(option) ?? option.defaultBool },
            set: { change(option, to: .bool($0)) }
        ))
    }

    /// A number of seconds, written in a small field ending in "s".
    private func seconds(_ option: ZHAOption) -> some View {
        HStack(spacing: DesignSystem.Spaces.half) {
            TextField("", text: Binding(
                get: { HANumberInput.text(of: state.value?.number(option) ?? option.defaultNumber) },
                set: { text in
                    if let number = Double(text.replacingOccurrences(of: ",", with: ".")) {
                        change(option, to: .number(number))
                    }
                }
            ))
            .keyboardType(.decimalPad)
            .multilineTextAlignment(.trailing)
            .frame(width: 72)
            .textFieldStyle(.roundedBorder)
            Text("s")
                .foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private func timeout(
        _ option: ZHAOption,
        _ label: String,
        _ description: String,
        isCustom: Binding<Bool>
    ) -> some View {
        ZHAActionRow(headline: label, supportingText: description) {
            Menu {
                Picker(label, selection: Binding(
                    get: { timeoutSelection(option, isCustom: isCustom.wrappedValue) },
                    set: { chosen in
                        isCustom.wrappedValue = chosen == 0
                        if chosen != 0 {
                            change(option, to: .number(Double(chosen)))
                        }
                    }
                )) {
                    ForEach(ZHAConfiguration.predefinedTimeouts, id: \.self) { seconds in
                        Text(timeoutTitle(seconds, isDefault: Double(seconds) == option.defaultNumber)).tag(seconds)
                    }
                    Text(strings.configurationPageTimeoutCustom).tag(0)
                }
            } label: {
                HStack(spacing: DesignSystem.Spaces.half) {
                    Text(timeoutLabel(option, isCustom: isCustom.wrappedValue))
                    MaterialDesignIconsImage(icon: .menuDownIcon, size: 20)
                }
                .foregroundStyle(Color.haPrimary)
            }
        }
        if isCustom.wrappedValue {
            ZHAActionRow(headline: strings.configurationPageCustomSeconds) {
                seconds(option)
            }
        }
    }

    /// The seconds chosen, `0` for "Custom" (`_getUnavailableDropdownValue`).
    private func timeoutSelection(_ option: ZHAOption, isCustom: Bool) -> Int {
        let seconds = Int(state.value?.number(option) ?? option.defaultNumber)
        return isCustom || !ZHAConfiguration.predefinedTimeouts.contains(seconds) ? 0 : seconds
    }

    private func timeoutLabel(_ option: ZHAOption, isCustom: Bool) -> String {
        let seconds = timeoutSelection(option, isCustom: isCustom)
        return seconds == 0
            ? strings.configurationPageTimeoutCustom
            : timeoutTitle(seconds, isDefault: Double(seconds) == option.defaultNumber)
    }

    private func timeoutTitle(_ seconds: Int, isDefault: Bool) -> String {
        let mark = isDefault ? " (\(strings.configurationPageTimeoutDefault))" : ""
        switch seconds {
        case 1800: return strings.configurationPageTimeout30Min(mark)
        case 3600: return strings.configurationPageTimeout1Hour(mark)
        case 7200: return strings.configurationPageTimeout2Hours(mark)
        case 21600: return strings.configurationPageTimeout6Hours(mark)
        case 43200: return strings.configurationPageTimeout12Hours(mark)
        default: return strings.configurationPageTimeout24Hours(mark)
        }
    }

    private func change(_ option: ZHAOption, to value: HADashboardValue) {
        guard var configuration = state.value else {
            return
        }
        configuration.set(option, to: value)
        state = .loaded(configuration)
    }

    private func load() async {
        switch await host.integrations(.zha(.configuration)) {
        case let .success(value):
            let configuration = ZHAConfiguration(value: value)
            customMains = configuration.isCustomTimeout(.considerUnavailableMains)
            customBattery = configuration.isCustomTimeout(.considerUnavailableBattery)
            state = .loaded(configuration)
        case let .failure(failure):
            state = .failed(failure.message)
        }
    }

    private func save() async {
        guard let configuration = state.value else {
            return
        }
        saveState = .inProgress
        switch await host.integrations(.zha(.updateConfiguration(configuration.dataValue))) {
        case .success: saveState = .success
        case .failure: saveState = .failure
        }
        try? await Task.sleep(for: .seconds(2))
        saveState = .idle
    }
}

#Preview {
    NavigationStack {
        ZHAOptionsPage(host: DashboardIntegrationsPreviewFixtures.host())
    }
}
