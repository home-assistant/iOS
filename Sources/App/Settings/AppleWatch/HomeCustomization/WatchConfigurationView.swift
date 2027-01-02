import Shared
import StoreKit
import SwiftUI

struct WatchConfigurationView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.requestReview) private var requestReview
    @StateObject private var viewModel: WatchConfigurationViewModel
    @StateObject private var serverSettings = AppleWatchServerSettingsStore()

    @State private var isLoaded = false
    @State private var showResetConfirmation = false
    @State private var addItemDestination: WatchAddItemDestination?
    @State private var showAddFolderSheet = false
    @State private var newFolderName: String = L10n.Watch.Configuration.Folder.defaultName
    @State private var isEditingItems = false

    /// Whether the screen brings its own `NavigationStack`. Off by default because the screen is
    /// normally pushed (from Settings), and nesting a navigation container inside a pushed destination
    /// leaves it blank and pops it straight back out. Only a modal presentation opts in.
    private let needsNavigationStack: Bool

    init(needsNavigationStack: Bool = false, viewModel: WatchConfigurationViewModel? = nil) {
        self.needsNavigationStack = needsNavigationStack
        self._viewModel = .init(wrappedValue: viewModel ?? WatchConfigurationViewModel())
    }

    var body: some View {
        if needsNavigationStack {
            NavigationStack {
                content
            }
        } else {
            content
        }
    }

    private var content: some View {
        List {
            AppleLikeListTopRowHeader(
                image: .watchVariantIcon,
                title: L10n.Watch.Configuration.Header.title,
                subtitle: L10n.Watch.Configuration.Header.subtitle
            )
            .onAppear {
                // Prevent trigger when popping nav controller
                guard !isLoaded else { return }
                viewModel.loadWatchConfig()
                isLoaded = true
            }
            AppleWatchServersSection(settings: serverSettings)
            complicationsSection
            layoutSection
            itemsSection
            assistSection
            resetView
            DebugDatabaseTransferSection(part: .watchConfiguration) {
                viewModel.loadWatchConfig()
            }
        }
        .navigationTitle(L10n.Settings.DetailsSection.AppleWatchRow.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(content: {
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: {
                    let success = viewModel.save()
                    if success {
                        requestReview()
                        dismiss()
                    }
                }, label: {
                    Text(verbatim: L10n.Watch.Configuration.Save.title)
                })
            }
        })
        .sheet(item: $addItemDestination, content: { destination in
            switch destination {
            case .entity, .area, .complication, .assist:
                if let magicItemType = destination.magicItemType, let pickerOption = destination.pickerOption {
                    MagicItemAddView(
                        context: .watch,
                        initialItemType: magicItemType,
                        visiblePickerOptions: [pickerOption],
                        allowMultipleSelection: true
                    ) { itemToAdd in
                        guard let itemToAdd else { return }
                        viewModel.addItem(itemToAdd)
                    }
                }
            case .assistPrompt:
                NavigationView {
                    AssistPromptMagicItemView(mode: .add) { itemToAdd in
                        viewModel.addItem(itemToAdd)
                    }
                }
                .navigationViewStyle(.stack)
            }
        })
        .alert(viewModel.errorMessage ?? L10n.errorLabel, isPresented: $viewModel.showError) {
            Button(action: {}, label: {
                Text(verbatim: L10n.okLabel)
            })
        }
        .sheet(isPresented: $showAddFolderSheet) {
            addFolderSheet
        }
        .listTopContentMargin()
    }

    private var resetView: some View {
        Button(L10n.Watch.Debug.DeleteDb.Reset.title, role: .destructive) {
            showResetConfirmation = true
        }
        .confirmationDialog(
            L10n.Watch.Debug.DeleteDb.Alert.title,
            isPresented: $showResetConfirmation,
            titleVisibility: .visible
        ) {
            Button(L10n.yesLabel, role: .destructive) {
                viewModel.deleteConfiguration { success in
                    if success {
                        dismiss()
                    }
                }
            }
            Button(L10n.noLabel, role: .cancel) {}
        }
    }

    private var complicationsSection: some View {
        Section {
            NavigationLink {
                #if os(iOS)
                ComplicationsRootView()
                #endif
            } label: {
                Label {
                    HStack(spacing: DesignSystem.Spaces.one) {
                        Text(L10n.Settings.DetailsSection.WatchRowComplications.title)
                        LabsBadge()
                    }
                } icon: {
                    MaterialDesignIconsImage(icon: .chartDonutIcon, size: SettingsItem.iconSize)
                }
            }
        }
    }

    private var layoutSection: some View {
        Section {
            Picker(L10n.Watch.Configuration.Layout.title, selection: Binding(
                get: { viewModel.watchConfig.resolvedLayout },
                set: { viewModel.watchConfig.layout = $0 }
            )) {
                ForEach(WatchLayout.allCases, id: \.rawValue) { layout in
                    Text(layout.name).tag(layout)
                }
            }
        } footer: {
            Text(verbatim: L10n.Watch.Configuration.Layout.footer)
        }
    }

    private var itemsSection: some View {
        Section {
            ForEach(Array(viewModel.watchConfig.items.keyedItems.enumerated()), id: \.element.key) { index, entry in
                makeListItem(item: entry.item, index: index)
            }
            .onMove { indices, newOffset in
                viewModel.moveItem(from: indices, to: newOffset)
            }
            .onDelete { indexSet in
                viewModel.deleteItem(at: indexSet)
            }
            addItemMenu
        } header: {
            ReorderableSectionHeader(
                title: FrontendStrings.uiPanelLovelaceStrategyHomeFavorites,
                isEditing: $isEditingItems
            )
        }
    }

    private var addItemMenu: some View {
        WatchAddItemMenu(
            showAddFolder: true,
            onSelectDestination: { addItemDestination = $0 },
            onAddFolder: {
                newFolderName = ""
                showAddFolderSheet = true
            }
        )
    }

    @ViewBuilder
    private var addFolderSheet: some View {
        NavigationStack {
            addFolderForm
        }
        .presentationDetents([.medium])
    }

    private var addFolderForm: some View {
        Form {
            Section(L10n.Watch.Configuration.FolderName.title) {
                TextField(L10n.Watch.Configuration.Folder.defaultName, text: $newFolderName)
                    .textInputAutocapitalization(.words)
            }
        }
        .navigationTitle(L10n.Watch.Configuration.NewFolder.title)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button(action: { showAddFolderSheet = false }) {
                    Text(L10n.cancelLabel)
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button(action: {
                    let name = newFolderName.trimmingCharacters(in: .whitespacesAndNewlines)
                    viewModel.addFolder(
                        named: name.isEmpty ? L10n.Watch.Configuration.Folder.defaultName : name
                    )
                    showAddFolderSheet = false
                }) {
                    Text(L10n.Watch.Configuration.AddFolder.title)
                }
            }
        }
    }

    private var assistSection: some View {
        Section {
            Toggle(isOn: $viewModel.watchConfig.assist.showAssist, label: {
                Text(verbatim: L10n.Watch.Configuration.ShowAssist.title)
            })
            if viewModel.watchConfig.assist.showAssist {
                HStack {
                    Text(L10n.Watch.Labels.SelectedPipeline.title)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    AssistPipelinePicker(
                        selectedServerId: $viewModel.watchConfig.assist.serverId,
                        selectedPipelineId: $viewModel.watchConfig.assist.pipelineId
                    )
                }
            }
        } header: {
            Text(verbatim: L10n.Widgets.Action.Name.assist)
        } footer: {
            Text(verbatim: L10n.Watch.Configuration.ShowAssist.footer)
        }
    }

    @ViewBuilder
    private func makeListItem(item: MagicItem, index: Int) -> some View {
        if item.type == .folder {
            NavigationLink {
                FolderDetailView(
                    folderId: item.id,
                    viewModel: viewModel,
                    hiddenServerIds: serverSettings.hiddenServerIds
                )
            } label: {
                itemRow(item: item)
            }
        } else if item.type == .complication {
            // Nothing to customize: the row on the watch renders from the complication's own
            // configuration, so a name or color set here would be silently ignored. Edit the
            // complication itself under Complications instead.
            itemRow(item: item)
        } else if item.type == .assistPrompt {
            NavigationLink {
                AssistPromptMagicItemView(mode: .edit, item: item) { updatedMagicItem in
                    viewModel.updateItem(updatedMagicItem, at: index)
                }
            } label: {
                itemRow(item: item)
            }
        } else {
            NavigationLink {
                MagicItemCustomizationView(mode: .edit, context: .watch, item: item) { updatedMagicItem in
                    viewModel.updateItem(updatedMagicItem, at: index)
                }
            } label: {
                itemRow(item: item)
            }
        }
    }

    private func itemRow(item: MagicItem) -> some View {
        MagicItemConfigurationRow(
            item: item,
            info: viewModel.magicItemInfo(for: item),
            iconColor: .haPrimary,
            isReorderIndicatorVisible: isEditingItems,
            isHidden: serverSettings.hiddenServerIds.contains(item.serverId)
        )
    }
}

#Preview {
    VStack {
        Text("Abc")
            .sheet(isPresented: .constant(true), content: {
                WatchConfigurationView()
            })
    }
}

extension WatchConfigurationView: SettingsScreenSearchable {
    static var settingsSearchEntries: [SettingsSearchEntry] {
        [
            SettingsSearchEntry(L10n.Settings.AppleWatch.Server.Show.title),
            SettingsSearchEntry(L10n.Settings.DetailsSection.WatchRowComplications.title),
            SettingsSearchEntry(L10n.Watch.Configuration.Layout.title),
            SettingsSearchEntry(FrontendStrings.uiPanelLovelaceStrategyHomeFavorites),
            SettingsSearchEntry(L10n.Watch.Configuration.AddItem.title),
            SettingsSearchEntry(L10n.Watch.Configuration.AddFolder.title),
            SettingsSearchEntry(L10n.Watch.Configuration.ShowAssist.title),
            SettingsSearchEntry(L10n.MagicItem.ItemType.AssistPrompt.title),
            SettingsSearchEntry(L10n.Watch.Labels.SelectedPipeline.title),
        ] + complicationsSearchEntries
    }

    private static var complicationsSearchEntries: [SettingsSearchEntry] {
        #if os(iOS)
        ComplicationsRootView.settingsSearchEntries
        #else
        []
        #endif
    }
}
