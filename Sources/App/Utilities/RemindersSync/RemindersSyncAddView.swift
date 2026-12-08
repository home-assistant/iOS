import Shared
import SwiftUI

struct RemindersSyncAddView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: RemindersSyncAddViewModel

    init(viewModel: RemindersSyncAddViewModel? = nil) {
        self._viewModel = StateObject(wrappedValue: viewModel ?? RemindersSyncAddViewModel())
    }

    var body: some View {
        NavigationView {
            Group {
                if viewModel.hasLoaded, !viewModel.hasTodoLists {
                    VStack(spacing: DesignSystem.Spaces.two) {
                        Image(systemSymbol: .checklist)
                            .font(.largeTitle)
                            .foregroundStyle(.secondary)
                        Text(L10n.RemindersSync.Add.NoTodoLists.title)
                            .font(.headline)
                        Text(L10n.RemindersSync.Add.NoTodoLists.message)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(DesignSystem.Spaces.four)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    Form {
                        if viewModel.servers.count > 1 {
                            Section {
                                Picker(L10n.RemindersSync.Add.server, selection: $viewModel.selectedServerId) {
                                    ForEach(viewModel.servers, id: \.identifier.rawValue) { server in
                                        Text(server.info.name).tag(String?.some(server.identifier.rawValue))
                                    }
                                }
                            }
                        }
                        Section(
                            header: Text(L10n.RemindersSync.Add.listsHeader),
                            footer: Text(L10n.RemindersSync.Add.listsFooter)
                        ) {
                            Picker(L10n.RemindersSync.Add.remindersList, selection: $viewModel.selectedReminderListId) {
                                ForEach(viewModel.reminderLists, id: \.calendarIdentifier) { list in
                                    Text(list.title).tag(String?.some(list.calendarIdentifier))
                                }
                            }
                            Picker(L10n.RemindersSync.Add.todoList, selection: $viewModel.selectedTodoEntityId) {
                                ForEach(viewModel.todoEntities, id: \.entityId) { entity in
                                    Text(entity.name).tag(String?.some(entity.entityId))
                                }
                            }
                        }
                        Section(
                            header: Text(L10n.RemindersSync.Add.direction),
                            footer: VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                                Text(directionFooter)
                                if viewModel.isDuplicate {
                                    Text(L10n.RemindersSync.Add.duplicateWarning)
                                        .foregroundStyle(.red)
                                }
                            }
                        ) {
                            Picker(L10n.RemindersSync.Add.direction, selection: $viewModel.direction) {
                                ForEach(RemindersSyncDirection.allCases) { direction in
                                    Text(direction.localizedTitle).tag(direction)
                                }
                            }
                            .pickerStyle(.inline)
                            .labelsHidden()
                        }
                    }
                }
            }
            .navigationTitle(L10n.RemindersSync.Add.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L10n.cancelLabel) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        viewModel.reloadServers()
                    } label: {
                        Image(systemSymbol: .arrowClockwise)
                    }
                    .accessibilityLabel(L10n.Settings.ConnectionSection.refreshServer)
                }
                ToolbarItem(placement: .confirmationAction) {
                    if !viewModel.hasLoaded || viewModel.hasTodoLists {
                        Button(L10n.saveLabel) {
                            if viewModel.save() {
                                dismiss()
                            }
                        }
                        .disabled(!viewModel.canSave)
                    }
                }
            }
            .onChange(of: viewModel.selectedServerId) { _ in
                viewModel.selectedServerChanged()
            }
            .task {
                await viewModel.load()
            }
            .onReceive(NotificationCenter.default.publisher(for: .appDatabaseUpdaterDidFinishRoutine)) { _ in
                // Re-read the entity cache so a list created in Home Assistant appears once its
                // server's update finishes.
                Task { await viewModel.load() }
            }
        }
    }

    private var directionFooter: String {
        switch viewModel.direction {
        case .bothWays:
            return L10n.RemindersSync.Add.DirectionFooter.bothWays
        case .toHomeAssistant:
            return L10n.RemindersSync.Add.DirectionFooter.toHomeAssistant
        case .toReminders:
            return L10n.RemindersSync.Add.DirectionFooter.toReminders
        }
    }
}

#Preview {
    RemindersSyncAddView()
}
