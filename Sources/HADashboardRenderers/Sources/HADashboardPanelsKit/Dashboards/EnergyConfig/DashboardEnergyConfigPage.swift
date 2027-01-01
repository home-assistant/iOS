import HADashboardUIKit
import SwiftUI

/// The energy configuration of Home Assistant's settings (`ha-config-energy`): a tab each for
/// electricity, gas, water and heat, and on each a card per kind of source, the tab's fixed costs
/// and its devices, with what the server finds wrong with each item above them. An item opens its
/// editor, a swipe removes it after asking, and each card adds one of its kind.
///
/// Meters that are not in the energy dashboard yet are suggested above the cards. The bar offers
/// which cards the energy dashboard shows, the diagnostics, and the meters that were dismissed.
///
/// An address that names an editor (`/config/energy/electricity/solar/new`) opens on it.
public struct DashboardEnergyConfigPage<Host: DashboardDashboardsHost>: View {
    @Environment(\.dashboardsStrings) private var allStrings
    @StateObject private var model: DashboardEnergyConfigModel<Host>
    @State private var tab: EnergyConfigTab
    @State private var removing: EnergyConfigItem?
    @State private var notice: DashboardsNotice?
    @State private var showsDismissed = false
    @State private var isCustomizing = false
    @State private var isGathering = false
    @State private var adding: EnergyConfigDraft?
    @State private var diagnostics: DashboardShareItem?
    @State private var toast: String?
    private let editor: EnergyConfigRoute.Editor?

    public init(host: Host, route: EnergyConfigRoute = EnergyConfigRoute(tab: .electricity)) {
        _model = StateObject(wrappedValue: DashboardEnergyConfigModel(host: host))
        _tab = State(initialValue: route.tab == .unknown ? .electricity : route.tab)
        self.editor = route.editor
    }

    private var strings: DashboardsEnergyStrings {
        allStrings.energy
    }

    public var body: some View {
        Group {
            if let document = model.document {
                if let editor {
                    editorPage(editor, in: document)
                } else {
                    list(document)
                }
            } else if let failure = model.failure {
                DashboardSystemLoadingView(failure: .some(failure))
            } else {
                DashboardSystemLoadingView(failure: nil)
            }
        }
        .task {
            await model.load()
        }
    }

    /// The editor an address names: of the item of its key, or of a new one. An item that is not
    /// there leaves the tab's own editor for a new one, as the frontend falls back to the tab.
    private func editorPage(_ editor: EnergyConfigRoute.Editor, in document: EnergyConfigDocument) -> some View {
        let group = EnergyConfigGroup(tab: tab, kind: editor.kind)
        return DashboardEnergyConfigEditorPage(
            model: model,
            group: group,
            item: editor.isNew ? nil : document.item(in: group, key: editor.key)
        )
    }

    /// The tab shown: an address may name one the server has nothing for.
    private var shownTab: EnergyConfigTab {
        model.features.tabs.contains(tab) ? tab : .electricity
    }

    private func list(_ document: EnergyConfigDocument) -> some View {
        let tab = shownTab
        let suggestions = model.suggestions(on: tab)
        return HAInsetList {
            Section {
                Picker(strings.text("caption"), selection: Binding(get: { shownTab }, set: { self.tab = $0 })) {
                    ForEach(model.features.tabs, id: \.self) { tab in
                        Text(strings.text("tabs.\(tab.rawValue)")).tag(tab)
                    }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            }
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets())
            Section {
                HAAlertView(strings.text("new_device_info"), alertType: .info)
                    .listRowInsets(EdgeInsets())
            }
            DashboardEnergySuggestionsSection(
                model: model,
                tab: tab,
                offered: suggestions.offered,
                dismissed: showsDismissed ? suggestions.dismissed : [],
                notice: $notice,
                onAdd: { adding = $0 }
            )
            ForEach(document.groups(on: tab, features: model.features), id: \.self) { group in
                DashboardEnergyConfigCard(
                    model: model,
                    group: group,
                    items: document.items(in: group),
                    removing: $removing,
                    notice: $notice
                )
            }
        }
        .refreshable {
            await model.load()
        }
        .navigationTitle(strings.text("caption"))
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            if model.isAdmin {
                ToolbarItemGroup(placement: .primaryAction) {
                    if !suggestions.dismissed.isEmpty {
                        Button {
                            showsDismissed.toggle()
                        } label: {
                            Label(
                                showsDismissed
                                    ? strings.text("suggestions.hide_dismissed")
                                    : strings.showDismissedMeters(suggestions.dismissed.count),
                                systemSymbol: showsDismissed ? .eyeSlash : .eye
                            )
                        }
                    }
                    Button {
                        Task {
                            await gatherDiagnostics()
                        }
                    } label: {
                        Label(strings.downloadDiagnostics, systemSymbol: .arrowDownCircle)
                    }
                    .disabled(isGathering)
                    Button {
                        isCustomizing = true
                    } label: {
                        Label(strings.text("customise.toolbar_action"), systemSymbol: .sliderHorizontal3)
                    }
                }
            }
        }
        .modifier(DashboardsNoticeAlert(notice: $notice))
        .navigationDestination(isPresented: Binding(get: { adding != nil }, set: { if !$0 { adding = nil } })) {
            if let adding {
                DashboardEnergyConfigEditorPage(model: model, group: adding.group, item: nil, preselected: adding)
            }
        }
        .sheet(isPresented: $isCustomizing) {
            DashboardEnergyCustomizeSheet(
                host: model.host,
                preferences: EnergyDashboardPreferences(value: document.value)
            ) {
                toast = strings.text("customise.saved")
            }
            .haSystemSpinners()
        }
        .dashboardShareSheet(item: $diagnostics)
        .overlay(alignment: .bottom) {
            if let toast {
                HAToast(toast)
                    .padding(DesignSystem.Spaces.two)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .task(id: toast) {
            guard toast != nil else {
                return
            }
            try? await Task.sleep(for: .seconds(3))
            if !Task.isCancelled {
                toast = nil
            }
        }
    }

    private func gatherDiagnostics() async {
        isGathering = true
        defer { isGathering = false }
        if let url = await model.diagnosticsFile() {
            diagnostics = DashboardShareItem(items: [url])
        }
    }
}

#Preview {
    NavigationStack {
        DashboardEnergyConfigPage(host: DashboardPanelsPreviewHost())
    }
}
