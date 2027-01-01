import HADashboardUIKit
import SwiftUI

/// The last step of a data entry flow: the icon of the integration it was for, with whether it worked, what
/// happened, and the devices it added, for the user to name and say the area of.
struct DataEntryFlowEndPage: View {
    private enum Constants {
        static let iconSize: CGFloat = 60
        static let iconCornerRadius: CGFloat = 12
    }

    @Environment(\.dashboardPanelStrings) private var strings
    @StateObject private var devices: DataEntryFlowDevicesModel
    @State private var failure: String?
    private let step: DataEntryFlowStep
    private let type: DataEntryFlowType
    private let words: DataEntryFlowWords
    private let close: () -> Void

    /// - Parameter close: Leaves the flow.
    init(
        host: some DashboardPanelsHost,
        step: DataEntryFlowStep,
        type: DataEntryFlowType,
        words: DataEntryFlowWords,
        close: @escaping () -> Void
    ) {
        let entryId = step.type == .createEntry && type == .configFlow ? step.result?["entry_id"]?.stringValue : nil
        self.init(
            devices: DataEntryFlowDevicesModel(host: host, entryId: entryId),
            step: step,
            type: type,
            words: words,
            close: close
        )
    }

    /// A page of devices of the caller's.
    init(
        devices: @autoclosure @escaping () -> DataEntryFlowDevicesModel,
        step: DataEntryFlowStep,
        type: DataEntryFlowType,
        words: DataEntryFlowWords,
        close: @escaping () -> Void
    ) {
        self.step = step
        self.type = type
        self.words = words
        self.close = close
        _devices = StateObject(wrappedValue: devices())
    }

    private var hasStopped: Bool { step.type == .abort }

    var body: some View {
        Group {
            if !devices.isRead {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .haFormGround()
            } else if devices.devices.isEmpty {
                centered
            } else {
                list
            }
        }
        .dashboardBottomButtons {
            Button {
                finish()
            } label: {
                Text(hasStopped ? strings.flow.close : strings.flow.finish)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.primaryButton)
            .disabled(devices.isSaving)
            .alert(failure ?? "", isPresented: Binding(get: { failure != nil }, set: { if !$0 { failure = nil } })) {
                // What could be saved is, and the flow is over whatever the rest said.
                Button(strings.flow.close, role: .cancel, action: close)
            }
        }
        .interactiveDismissDisabled(devices.isSaving)
        .task {
            await devices.follow()
        }
    }

    /// Nothing but what happened: in the middle of the page, which scrolls when it is too small for it.
    private var centered: some View {
        GeometryReader { page in
            ScrollView {
                header
                    .padding(DesignSystem.Spaces.four)
                    .frame(maxWidth: .infinity, minHeight: page.size.height)
            }
        }
        .haFormGround()
    }

    private var list: some View {
        HAFormPage {
            Section {
                header
                    .padding(.vertical, DesignSystem.Spaces.two)
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets())
            }
            ForEach(devices.devices) { device in
                Section {
                    DashboardFormView(
                        fields: devices.fields(for: device),
                        data: Binding(get: { devices.data(of: device) }, set: { devices.setData($0, of: device) }),
                        isDisabled: devices.isSaving,
                        label: { field, _ in label(of: field) }
                    )
                } header: {
                    Text(title(of: device))
                        .textCase(nil)
                }
            }
        }
    }

    private var header: some View {
        HAOutcomeHeader(heading, outcome: hasStopped ? .stopped : .success) {
            DashboardIntegrationIcon(
                domain: step.result?["domain"]?.stringValue ?? words.domain(of: step),
                size: Constants.iconSize,
                fallback: .puzzleOutlineIcon
            )
            // Some are a square of their own colour.
            .clipShape(RoundedRectangle(cornerRadius: Constants.iconCornerRadius, style: .continuous))
        } detail: {
            if let detail {
                HAMarkdownText(detail)
            }
        }
    }

    /// What happened, as the frontend says it.
    private var heading: String {
        let flow = strings.flow
        if hasStopped {
            return flow.aborted
        }
        switch type {
        case .optionsFlow: return flow.optionsSaved
        case .repairFlow: return flow.repaired
        default: return made
        }
    }

    /// What the integration says about it, or else what the heading leaves out.
    private var detail: String? {
        let flow = strings.flow
        if hasStopped {
            return words.abortReason(of: step) ?? step.reason ?? flow.failed
        }
        if let description = words.createEntryDescription(of: step) {
            return description
        }
        switch type {
        case .optionsFlow, .repairFlow: return integrationName
        default: return String(format: flow.createdConfig, made)
        }
    }

    private var integrationName: String? {
        words.integrationTitle(words.domain(of: step))
    }

    /// What the flow made, as the server calls it.
    private var made: String {
        step.title.flatMap { $0.isEmpty ? nil : $0 } ?? integrationName ?? words.domain(of: step)
    }

    private func label(of field: HADashboardFormField) -> String {
        switch DataEntryFlowDevicesModel.Field(rawValue: field.name) {
        case .name: strings.flow.deviceName
        case .area: strings.flow.area
        case nil: field.name
        }
    }

    /// What tells a device from the others the flow added, its name being one of its fields.
    private func title(of device: ConfigDevice) -> String {
        let known = [device.modelName, device.manufacturer].compactMap { $0 }.filter { !$0.isEmpty }
        return known.isEmpty ? device.displayName ?? "" : known.joined(separator: " · ")
    }

    private func finish() {
        Task {
            failure = await devices.save(strings.flow)
            if failure == nil {
                close()
            }
        }
    }
}

#Preview {
    let host = DashboardRegistriesPreviewHost()
    let start = DataEntryFlowStart.config(handler: "sun")
    return NavigationStack {
        if let step = DataEntryFlowStep(DashboardFlowPreviewFixtures.step(for: "sun")) {
            DataEntryFlowEndPage(
                host: host,
                step: step,
                type: start.type,
                words: DataEntryFlowWords(start: start, translations: DashboardFlowPreviewFixtures.translations),
                close: {}
            )
        }
    }
    .environmentObject(host.context)
}
