import HADashboardUIKit
import SwiftUI

/// "Create helper" (`dialog-helper-detail`'s list): the helpers the server sets up, by name. One
/// set up with a flow pushes the flow; the ones the frontend creates with forms of its own
/// (toggles, counters, timers…) have no native version yet, which the host is asked to say.
///
/// It is shown in a navigation stack of its own, in a sheet, or pushed on one.
public struct DashboardCreateHelperPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    @StateObject private var model = DashboardIntegrationPickerModel()
    @State private var query = ""
    @State private var flow: DataEntryFlowStart?
    private let isPushed: Bool
    private let onFinish: (DataEntryFlowStep?) -> Void
    private let onFormHelper: ((IntegrationDescription) -> Bool)?

    /// - Parameters:
    ///   - isPushed: Whether the page is pushed on a stack, whose back button then leaves it.
    ///   - onFormHelper: Told the helper picked when it is one the frontend creates with a form of
    ///     its own; `true` when the caller shows that form.
    public init(
        host: Host,
        isPushed: Bool = false,
        onFormHelper: ((IntegrationDescription) -> Bool)? = nil,
        onFinish: @escaping (DataEntryFlowStep?) -> Void = { _ in }
    ) {
        self.host = host
        self.isPushed = isPushed
        self.onFormHelper = onFormHelper
        self.onFinish = onFinish
    }

    public var body: some View {
        let flowStrings = strings.flow
        Group {
            if let descriptions = model.descriptions {
                let helpers = descriptions.helpers.filter { $0.matches(query) }
                HAInsetList {
                    if helpers.isEmpty {
                        DashboardConfigEmptyRow(text: flowStrings.noResults)
                    }
                    ForEach(helpers) { helper in
                        Button {
                            if model.hasFlow(helper) {
                                flow = .config(handler: helper.domain)
                            } else if onFormHelper?(helper) != true {
                                host.presentUnavailable(helper.name)
                            }
                        } label: {
                            HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                                DashboardIntegrationIcon(domain: helper.domain)
                                Text(helper.name)
                                Spacer(minLength: .zero)
                            }
                        }
                        .haTextStyle(.primary)
                    }
                }
                .searchable(text: $query)
            } else if model.hasFailed {
                HAEmptyStateView(icon: .alertCircleOutlineIcon, description: flowStrings.failed) {}
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle(flowStrings.createHelper)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if !isPushed {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                }
            }
        }
        .navigationDestination(isPresented: Binding(get: { flow != nil }, set: { if !$0 { flow = nil } })) {
            if let flow {
                DashboardDataEntryFlowPage(host: host, start: flow, isPushed: true, onFinish: finish)
                    .modifier(host.surroundings())
            }
        }
        .task {
            if model.descriptions == nil {
                await model.load(.helper) { await host.dataEntryFlow($0) }
            }
        }
    }

    /// The flow pushed from the page was closed: the page goes with one that is done.
    private func finish(_ ended: DataEntryFlowStep?) {
        onFinish(ended)
        if ended != nil {
            dismiss()
        }
    }
}

#Preview {
    NavigationStack {
        DashboardCreateHelperPage(host: DashboardPanelsPreviewHost())
    }
}
