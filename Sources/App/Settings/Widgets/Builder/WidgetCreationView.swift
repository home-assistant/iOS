import GRDB
import SFSafeSymbols
import Shared
import SwiftUI
import WidgetKit

struct WidgetCreationView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: WidgetCreationViewModel
    @State private var isEditingItems = false
    private let dismissAction: () -> Void

    /// Whether the screen brings its own `NavigationStack`. Off by default because the screen is
    /// normally pushed (from the custom widgets list), and nesting a navigation container inside a
    /// pushed destination leaves it blank and pops it straight back out. Only a modal presentation,
    /// which has no surrounding stack to inherit, opts in.
    private let needsNavigationStack: Bool

    init(
        needsNavigationStack: Bool = false,
        widget: CustomWidget = CustomWidget(id: UUID().uuidString, name: "", items: []),
        dismissAction: @escaping () -> Void
    ) {
        self.needsNavigationStack = needsNavigationStack
        self._viewModel = .init(wrappedValue: .init(widget: widget))
        self.dismissAction = dismissAction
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
        SettingsList(hasEditableRows: true) {
            widgetPreview
            nameField
            itemsView
            documentation
        }
        .navigationTitle(L10n.Settings.Widgets.Create.title)
        .toolbar {
            #if targetEnvironment(macCatalyst)
            if needsNavigationStack {
                ToolbarItem(placement: .topBarLeading) {
                    CloseButton {
                        dismiss()
                    }
                }
            }
            #endif
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    viewModel.save()
                } label: {
                    Text(verbatim: L10n.saveLabel)
                }
            }
        }
        .onAppear {
            viewModel.load()
        }
        .onChange(of: viewModel.shouldDismiss) { newValue in
            if newValue {
                dismiss()
                dismissAction()
            }
        }
        .sheet(isPresented: $viewModel.showAddItem) {
            MagicItemAddView(context: .widget, allowMultipleSelection: true) { magicItem in
                guard let magicItem else { return }
                viewModel.addItem(magicItem)
            }
        }
        .alert("", isPresented: $viewModel.showError, actions: {
            Button(action: {
                /* no-op */
            }, label: {
                Text(verbatim: L10n.okLabel)
            })
        }, message: {
            Text(viewModel.errorMessage)
        })
    }

    private var widgetPreview: some View {
        HStack {
            Spacer()
            VStack {
                if viewModel.widget.items.isEmpty {
                    Button(action: {
                        viewModel.showAddItem = true
                    }, label: {
                        Image(systemSymbol: .plus)
                            .font(.system(size: 30))
                            .foregroundStyle(Color(uiColor: .secondaryLabel))
                    })
                } else {
                    widgetPreviewItems
                }
            }
            .frame(width: widthForPreview(), height: heightForPreview())
            .background(Color.primaryBackground)
            .clipShape(RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.twoAndMicro))
            .shadow(color: .black.opacity(0.1), radius: 2)
            .padding(.vertical)
            Spacer()
        }
        .listRowBackground(Color.clear)
    }

    private var documentation: some View {
        Section {
            WidgetDocumentationLink()
        }
    }

    private var nameField: some View {
        Section(L10n.Settings.Widgets.Create.Name.title) {
            TextField(L10n.Settings.Widgets.Create.Name.placeholder, text: $viewModel.widget.name)
        }
    }

    private var itemsView: some View {
        Section {
            ForEach(Array(viewModel.widget.items.keyedItems.enumerated()), id: \.element.key) { index, entry in
                makeListItem(item: entry.item, index: index)
            }
            .onMove { indices, newOffset in
                viewModel.moveItem(from: indices, to: newOffset)
            }
            .onDelete { indexSet in
                viewModel.deleteItem(at: indexSet)
            }
            Button {
                viewModel.showAddItem = true
            } label: {
                Label(L10n.Settings.Widgets.Create.AddItem.title, systemSymbol: .plus)
            }
        } header: {
            ReorderableSectionHeader(
                title: L10n.Watch.Configuration.Items.title,
                isEditing: $isEditingItems
            )
        } footer: {
            Text(verbatim: L10n.Settings.Widgets.Create.Footer.title)
                .settingsListFooter()
        }
    }

    private func makeListItem(item: MagicItem, index: Int) -> some View {
        HStack {
            NavigationLink {
                MagicItemCustomizationView(mode: .edit, context: .widget, item: item) { updatedMagicItem in
                    viewModel.updateItem(updatedMagicItem, at: index)
                }
            } label: {
                MagicItemConfigurationRow(
                    item: item,
                    info: viewModel.magicItemInfo(for: item),
                    iconColor: .haPrimary,
                    isReorderIndicatorVisible: isEditingItems
                )
            }
            Spacer()
            #if targetEnvironment(macCatalyst) || os(macOS)
            Button {
                viewModel.deleteItem(at: IndexSet(integer: index))
            } label: {
                Image(systemSymbol: .trash)
                    .foregroundStyle(.red)
            }
            .buttonStyle(.borderless)
            #endif
        }
    }

    private var widgetPreviewItems: some View {
        let models = zip(viewModel.widget.items, viewModel.widget.itemKeys).map { magicItem, itemKey in
            let info = viewModel.magicItemInfo(for: magicItem)
            let textColor = Color(hex: magicItem.customization?.textColor)
            let iconColor = Color(hex: magicItem.customization?.customIconColor)
            let backgroundColor = Color(hex: magicItem.customization?.backgroundColor)
            let icon: MaterialDesignIcons = {
                if let info {
                    return magicItem.icon(info: info)
                } else {
                    return .gridIcon
                }
            }()

            let title: String = {
                if let info {
                    return magicItem.name(info: info)
                } else {
                    return magicItem.id
                }
            }()

            return WidgetBasicViewModel(
                id: itemKey,
                title: title,
                subtitle: nil,
                interactionType: .appIntent(.refresh),
                icon: icon,
                showIconBackground: magicItem.controlsEntityFromWidget(
                    defaults: Current.settingsStore.widgetTileActionDefaults
                ),
                textColor: textColor,
                iconColor: iconColor,
                backgroundColor: backgroundColor,
                useCustomColors: magicItem.customization?.useCustomColors ?? false
            )
        }
        let modelsCount = models.count
        let columnCount = WidgetFamilySizes.columns(family: widgetFamilyPreview(), modelCount: modelsCount)
        let rows = Array(WidgetFamilySizes.rows(count: columnCount, models: models))
        return WidgetBasicView(
            type: .button,
            rows: rows,
            sizeStyle: WidgetFamilySizes.sizeStyle(
                family: widgetFamilyPreview(),
                modelsCount: modelsCount,
                rowsCount: rows.count
            ),
            family: widgetFamilyPreview()
        )
        .environment(\.widgetFamily, widgetFamilyPreview())
    }

    private func widgetFamilyPreview() -> WidgetFamily {
        if viewModel.widget.items.count <= 3 {
            return .systemSmall
        } else if viewModel.widget.items.count <= 6 {
            return .systemMedium
        } else {
            return .systemLarge
        }
    }

    private func heightForPreview() -> CGFloat {
        viewModel.widget.items.count <= 6 ? 160 : 310
    }

    private func widthForPreview() -> CGFloat {
        viewModel.widget.items.count <= 3 ? 160 : 350
    }
}

#Preview {
    NavigationStack {
        WidgetCreationView {}
    }
}
