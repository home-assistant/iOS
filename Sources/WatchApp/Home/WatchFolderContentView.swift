import SFSafeSymbols
import Shared
import SwiftUI

/// A folder's contents, pushed by `WatchFolderRow` through the home screen's `NavigationStack`.
/// The navigation bar stays hidden — the custom header provides the back button (via `dismiss`),
/// keeping the same look it had before folders were real pushes.
struct WatchFolderContentView: View {
    let folderId: String
    @ObservedObject var viewModel: WatchHomeViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var isEditing = false
    @State private var activeSheet: WatchHomeView.HomeSheet?

    private var folder: MagicItem? {
        viewModel.watchConfig.items.first(where: { $0.type == .folder && $0.id == folderId })
    }

    private var visibleItems: [VisibleMagicItem] {
        viewModel.visibleItems(inFolder: folderId)
    }

    var body: some View {
        List {
            header
            itemsContent
            if isEditing {
                // The header's Done scrolls off once the list is long enough to reorder in, so
                // finishing is reachable from the bottom too — matching the home screen's footer.
                doneFooterRow
            } else {
                addRow
            }
        }
        .id(viewModel.configVersion)
        .ignoresSafeArea([.all], edges: .top)
        .navigationTitle("")
        .navigationBarBackButtonHidden(true)
        .modify { view in
            if #available(watchOS 11.0, *) {
                view.toolbarVisibility(.hidden, for: .navigationBar)
            } else {
                view.toolbar(.hidden, for: .navigationBar)
            }
        }
        .sheet(item: $activeSheet) { sheet in
            switch sheet {
            case .add:
                WatchConfigAddView(viewModel: viewModel, folderId: folderId)
            case let .edit(editable):
                NavigationView {
                    WatchConfigItemEditView(
                        mode: .edit,
                        placeholderName: viewModel.info(for: editable.item).name,
                        item: editable.item,
                        info: viewModel.info(for: editable.item)
                    ) { item in
                        viewModel.updateItem(
                            item,
                            at: editable.index,
                            inFolder: folderId,
                            info: viewModel.info(for: editable.item)
                        )
                        // Edit mode saves everything at once when it ends.
                        if !isEditing {
                            viewModel.saveConfig()
                        }
                        activeSheet = nil
                    } onDelete: {
                        viewModel.removeItem(editable.item, at: editable.index, inFolder: folderId)
                        viewModel.saveConfig()
                        activeSheet = nil
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var itemsContent: some View {
        if !isEditing, viewModel.watchConfig.resolvedLayout == .grid {
            gridContent
        } else {
            listItems
        }
    }

    private var listItems: some View {
        // Holding a row goes through `watchHoldPrompt`, never a gesture on the row: that swallows the tap of
        // the `Button` it is built from on watchOS before 26, which left every item unresponsive.
        ForEach(Array(visibleItems.enumerated()), id: \.element.rowId) { position, entry in
            if isEditing {
                editingRow(for: entry, at: position)
            } else {
                row(for: entry)
                    .watchHoldPrompt { holdPrompt(for: entry) }
            }
        }
        .onMove(perform: isEditing ? moveItems : nil)
        .onDelete(perform: isEditing ? deleteItems : nil)
    }

    // Complications follow the grid as full-width rows: a rectangular layout has nothing to show
    // inside a 60-point square tile.
    @ViewBuilder
    private var gridContent: some View {
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: 60), spacing: DesignSystem.Spaces.one)],
            spacing: DesignSystem.Spaces.one
        ) {
            ForEach(visibleItems.filter { $0.item.type != .complication }, id: \.rowId) { entry in
                let item = entry.item
                Group {
                    if item.type == .area {
                        WatchAreaItemRow(item: item, itemInfo: viewModel.info(for: item), layout: .grid)
                    } else if item.isAssist {
                        WatchAssistItemRow(item: item, itemInfo: viewModel.info(for: item), layout: .grid)
                    } else {
                        WatchMagicViewRow(item: item, itemInfo: viewModel.info(for: item), layout: .grid)
                    }
                }
                .watchHoldPrompt { holdPrompt(for: entry) }
            }
        }
        .listRowBackground(Color.clear)
        .listRowInsets(EdgeInsets())
        ForEach(visibleItems.filter { $0.item.type == .complication }, id: \.rowId) { entry in
            WatchComplicationRow(item: entry.item, itemInfo: viewModel.info(for: entry.item))
                .watchHoldPrompt { holdPrompt(for: entry) }
        }
    }

    /// What holding a favorite outside of edit mode offers.
    private func holdPrompt(for entry: VisibleMagicItem) -> WatchHoldPrompt {
        viewModel.favoritePrompt(for: entry, inFolder: folderId) { edit(entry) }
    }

    private func edit(_ entry: VisibleMagicItem) {
        activeSheet = .edit(.init(id: entry.item.serverUniqueId, item: entry.item, index: entry.index))
    }

    private func editingRow(for entry: VisibleMagicItem, at position: Int) -> some View {
        VStack(spacing: DesignSystem.Spaces.half) {
            Button {
                edit(entry)
            } label: {
                WatchConfigItemRow(item: entry.item, itemInfo: viewModel.info(for: entry.item))
            }
            .buttonStyle(.plain)
            WatchReorderControls(
                upDisabled: position == 0,
                downDisabled: position == visibleItems.count - 1,
                onUp: { viewModel.moveItemUpInFolder(folderId: folderId, at: position) },
                onDown: { viewModel.moveItemDownInFolder(folderId: folderId, at: position) }
            )
        }
        .watchConfigRowBackground()
    }

    @ViewBuilder
    private func row(for entry: VisibleMagicItem) -> some View {
        let item = entry.item
        if item.type == .area {
            WatchAreaItemRow(
                item: item,
                itemInfo: viewModel.info(for: item),
                subtitle: viewModel.serverName(for: item)
            )
        } else if item.type == .complication {
            WatchComplicationRow(item: item, itemInfo: viewModel.info(for: item))
        } else if item.isAssist {
            WatchAssistItemRow(item: item, itemInfo: viewModel.info(for: item))
        } else {
            WatchMagicViewRow(
                item: item,
                itemInfo: viewModel.info(for: item),
                subtitle: viewModel.serverName(for: item),
                areaName: viewModel.areaName(for: item)
            )
        }
    }

    private var header: some View {
        HStack {
            Button {
                if isEditing {
                    withAnimation { isEditing = false }
                    viewModel.saveConfig()
                }
                dismiss()
            } label: {
                Image(systemSymbol: .chevronLeft)
            }
            .buttonStyle(.plain)
            .circularGlassOrLegacyBackground()
            Text(folder?.displayText ?? L10n.Watch.Configuration.Folder.defaultName)
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)
            if isEditing {
                doneButton
            } else if !visibleItems.isEmpty {
                editButton
            }
        }
        .listRowBackground(Color.clear)
        .padding(.top, DesignSystem.Spaces.one)
    }

    private var editButton: some View {
        Button {
            enterEditMode()
        } label: {
            Image(systemSymbol: .pencil)
        }
        .buttonStyle(.plain)
        .circularGlassOrLegacyBackground()
    }

    private var addRow: some View {
        Button {
            activeSheet = .add
        } label: {
            Label(L10n.Watch.Config.Add.title, systemSymbol: .plus)
                .frame(maxWidth: .infinity, minHeight: 52)
                .contentShape(Rectangle())
        }
        .watchHomeItemRowStyle(tint: nil)
    }

    private var doneFooterRow: some View {
        HStack {
            Spacer()
            doneButton
            Spacer()
        }
        .padding(DesignSystem.Spaces.one)
        .listRowBackground(Color.clear)
    }

    private var doneButton: some View {
        Button {
            withAnimation { isEditing = false }
            viewModel.saveConfig()
        } label: {
            Image(systemSymbol: .checkmark)
        }
        .buttonStyle(.plain)
        .circularGlassOrLegacyBackground(tint: .haPrimary)
    }

    private func enterEditMode() {
        withAnimation { isEditing = true }
    }

    private func moveItems(from source: IndexSet, to destination: Int) {
        viewModel.moveItemWithinFolder(folderId: folderId, from: source, to: destination)
    }

    private func deleteItems(at offsets: IndexSet) {
        viewModel.deleteItemInFolder(folderId: folderId, at: offsets)
    }
}
