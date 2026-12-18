import HADashboardUI
import Shared
import SwiftUI

/// The updates page of Home Assistant's settings (`ha-config-section-updates`), drawn the way
/// the app's settings are: a section for Home Assistant's own updates, one for each integration's
/// by its name, one for the apps, then the skipped updates when asked for and the ones that cannot
/// be installed from here. A row opens the update's details, where it is installed or skipped; a
/// section's button installs all of its updates.
struct NativeUpdatesPage: View {
    @ObservedObject private var viewModel: NativeHomeViewModel
    @ObservedObject private var states: DashboardStateStore
    @State private var showsSkipped = false
    @State private var isChecking = false
    /// What checking for updates found to say.
    @State private var checkResult: CheckResult?

    /// How long the frontend waits for the updates to say they were checked: they never say
    /// when all are done.
    private static var checkDuration: Duration {
        .seconds(15)
    }

    /// What checking for updates says.
    private enum CheckResult: Identifiable {
        case noUpdateEntities
        case notLoaded
        case noNewUpdates

        var id: Self {
            self
        }
    }

    init(viewModel: NativeHomeViewModel) {
        self.viewModel = viewModel
        self.states = viewModel.context.states
    }

    private var context: DashboardContext {
        viewModel.context
    }

    var body: some View {
        let page = UpdatesPage(entities: states.all, presenter: context.presenter, showsSkipped: showsSkipped)
        List {
            if page.isEmpty {
                Section {
                    Text(L10n.NativeHome.Updates.noUpdates)
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                }
            }
            ForEach(page.groups) { group in
                Section {
                    rows(group.rows)
                } header: {
                    header(group)
                }
            }
            if !page.skipped.isEmpty {
                Section(L10n.NativeHome.Updates.skippedTitle) {
                    rows(page.skipped)
                }
            }
            if !page.notInstallable.isEmpty {
                Section(L10n.NativeHome.Updates.notInstallableTitle) {
                    rows(page.notInstallable)
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(L10n.NativeHome.Updates.title)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    Task {
                        await checkForUpdates()
                    }
                } label: {
                    if isChecking {
                        ProgressView()
                    } else {
                        Label(L10n.NativeHome.Updates.check, systemSymbol: .arrowClockwise)
                    }
                }
                .disabled(isChecking)
            }
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    // A button with a tick rather than a toggle: a toggle in a bar's menu here does
                    // not take a tap.
                    Button {
                        showsSkipped.toggle()
                    } label: {
                        if showsSkipped {
                            Label(L10n.NativeHome.Updates.showSkipped, systemSymbol: .checkmark)
                        } else {
                            Text(L10n.NativeHome.Updates.showSkipped)
                        }
                    }
                } label: {
                    Label(L10n.NativeHome.Updates.title, systemSymbol: .ellipsis)
                }
            }
        }
        .alert(
            checkResult.map(title(of:)) ?? "",
            isPresented: Binding(get: { checkResult != nil }, set: { if !$0 { checkResult = nil } }),
            presenting: checkResult
        ) { _ in
            Button(L10n.okLabel, role: .cancel) {}
        } message: { result in
            if let message = message(of: result) {
                Text(message)
            }
        }
    }

    private func rows(_ rows: [UpdateRow]) -> some View {
        ForEach(rows) { row in
            Button {
                context.run(.moreInfo(entityId: row.entityId))
            } label: {
                NativeUpdateRow(row: row)
            }
            .tint(Color(uiColor: .label))
        }
    }

    /// The section's name, with its button to install all of it where it has one.
    private func header(_ group: UpdateGroup) -> some View {
        HStack {
            Text(title(of: group))
            Spacer(minLength: .zero)
            if group.showsUpdateAll {
                Button(group.rows.count > 1 ? L10n.NativeHome.Updates.updateAll : L10n.NativeHome.Updates.update) {
                    install(group)
                }
                .font(.subheadline.weight(.semibold))
                .textCase(nil)
                .disabled(group.isInstallingAll)
            }
        }
    }

    private func title(of group: UpdateGroup) -> String {
        switch group.kind {
        case .system: L10n.NativeHome.Updates.groupSystem
        case .apps: L10n.NativeHome.Updates.groupApps
        case let .integration(domain): group.title ?? domain
        }
    }

    // MARK: - Acting

    /// `installUpdates`: the group's updates that are not being installed already.
    private func install(_ group: UpdateGroup) {
        let entityIds = group.rows.filter { !$0.isInstalling }.map(\.entityId)
        guard !entityIds.isEmpty else {
            return
        }
        context.perform(.performAction(HADashboardServiceCall(
            domain: Domain.update.rawValue,
            service: Service.install.rawValue,
            target: ["entity_id": .array(entityIds.map(HADashboardValue.string))]
        )))
    }

    /// `checkForEntityUpdates`: asks every update that is not a stale copy of a past one to check
    /// again, and says when none could be asked or nothing changed.
    private func checkForUpdates() async {
        let updates = states.all.filter { Domain(entityId: $0.entityId) == .update }
        let entityIds = updates.filter { $0.attributes.dictionary["restored"] as? Bool != true }.map(\.entityId)
        guard !entityIds.isEmpty else {
            checkResult = updates.isEmpty ? .noUpdateEntities : .notLoaded
            return
        }
        let before = Dictionary(uniqueKeysWithValues: updates.map { ($0.entityId, $0.lastUpdated) })
        isChecking = true
        defer { isChecking = false }
        context.perform(.performAction(HADashboardServiceCall(
            domain: "homeassistant",
            service: "update_entity",
            target: ["entity_id": .array(entityIds.map(HADashboardValue.string))]
        )))
        try? await Task.sleep(for: Self.checkDuration)
        let changed = states.all.contains { entity in
            Domain(entityId: entity.entityId) == .update && before[entity.entityId] != entity.lastUpdated
        }
        if !changed {
            checkResult = .noNewUpdates
        }
    }

    private func title(of result: CheckResult) -> String {
        switch result {
        case .noUpdateEntities, .notLoaded: L10n.NativeHome.Updates.NoUpdateEntities.title
        case .noNewUpdates: L10n.NativeHome.Updates.noNewUpdates
        }
    }

    private func message(of result: CheckResult) -> String? {
        switch result {
        case .noUpdateEntities: L10n.NativeHome.Updates.NoUpdateEntities.message
        case .notLoaded: L10n.NativeHome.Updates.NotLoaded.message
        case .noNewUpdates: nil
        }
    }
}

#Preview {
    NavigationStack {
        NativeUpdatesPage(viewModel: NativeHomeViewModel(server: ServerFixture.standard))
    }
}
