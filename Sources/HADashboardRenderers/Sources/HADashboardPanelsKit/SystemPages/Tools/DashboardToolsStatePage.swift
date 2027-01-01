import HADashboardUIKit
import HAKit
import SwiftUI

/// An entity in the developer tools' states (`tools-state-sidebar`'s details), pushed from the
/// list: its id, state, when it last changed and was updated, and its attributes, as rows or as
/// YAML. The bar sets its state, and its menu copies its id, goes to its history or opens its
/// details.
struct DashboardToolsStatePage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    @ObservedObject private var states: DashboardStateStore
    /// Whether the attributes are written as YAML: the frontend's `devToolsStatesYaml`.
    @AppStorage("devToolsStatesYaml") private var isYAML = false
    @State private var isSettingState: Bool
    private let entityId: String

    /// - Parameter setsState: Whether Set state is open at once, as a link's `view=set_state` asks.
    init(host: Host, entityId: String, setsState: Bool = false) {
        self.host = host
        self.states = host.context.states
        self.entityId = entityId
        self._isSettingState = State(initialValue: setsState)
    }

    private var strings: SystemPagesToolsStrings {
        pagesStrings.tools
    }

    var body: some View {
        let entity = states.entity(entityId)
        Group {
            if let entity {
                details(entity)
            } else {
                HAEmptyStateView(
                    icon: .helpCircleOutlineIcon,
                    heading: strings.statesNotFoundTitle,
                    description: strings.statesNotFound
                ) {}
            }
        }
        .navigationTitle(entity == nil ? entityId : host.context.entityName(entityId))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if let entity {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button {
                        isSettingState = true
                    } label: {
                        Label(strings.statesSetState, systemSymbol: .pencil)
                    }
                    Menu {
                        Button {
                            UIPasteboard.general.string = entityId
                        } label: {
                            Label(strings.statesCopyEntityId, systemSymbol: .docOnDoc)
                        }
                        Button {
                            host.context.perform(.navigate(path: ToolsStateHistory.address(
                                entityId: entityId,
                                since: entity.lastChanged
                            )))
                        } label: {
                            Label(strings.statesHistory, systemSymbol: .clockArrowCirclepath)
                        }
                        Button {
                            host.context.perform(.moreInfo(entityId: entityId))
                        } label: {
                            Label(strings.statesMoreInfo, systemSymbol: .infoCircle)
                        }
                    } label: {
                        Label(strings.menu, systemSymbol: .ellipsisCircle)
                    }
                }
            }
        }
        .sheet(isPresented: $isSettingState) {
            NavigationStack {
                DashboardToolsSetStateView(host: host, entityId: entityId)
            }
            .modifier(host.surroundings())
        }
    }

    private func details(_ entity: HAEntity) -> some View {
        let attributes = HADashboardValue(any: entity.attributes.dictionary)
        return HAInsetList {
            Section {
                LabeledContent(strings.statesEntity, value: entityId)
                LabeledContent(strings.statesState, value: entity.state)
                LabeledContent(strings.statesLastChanged, value: format(entity.lastChanged))
                LabeledContent(strings.statesLastUpdated, value: format(entity.lastUpdated))
            }
            .textSelection(.enabled)
            if let object = attributes.objectValue, !object.isEmpty {
                Section {
                    if isYAML {
                        Text(attributes.displayText)
                            .haFont(.footnote.monospaced())
                            .textSelection(.enabled)
                    } else {
                        ForEach(object.keys.sorted(), id: \.self) { name in
                            LabeledContent(name, value: object[name]?.displayText ?? "")
                                .textSelection(.enabled)
                        }
                    }
                } header: {
                    HStack {
                        Text(strings.statesAttributes)
                        Spacer()
                        Picker(strings.statesAttributes, selection: $isYAML) {
                            Text(strings.statesVisual).tag(false)
                            Text(strings.statesYAML).tag(true)
                        }
                        .pickerStyle(.segmented)
                        .fixedSize()
                        .textCase(nil)
                    }
                }
            }
        }
    }

    private func format(_ date: Date) -> String {
        host.context.presenter.dateTimeWithSecondsText(date)
    }
}

#Preview {
    NavigationStack {
        DashboardToolsStatePage(host: DashboardSystemPagesPreviewHost(), entityId: "light.ceiling")
    }
}
