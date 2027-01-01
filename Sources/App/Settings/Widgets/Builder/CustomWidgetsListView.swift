import Shared
import SwiftUI

struct CustomWidgetsListView: View {
    @Environment(\.openURL) private var openURL
    @StateObject private var viewModel = WidgetBuilderViewModel()
    @State private var showDeleteConfirmation = false
    #if targetEnvironment(macCatalyst)
    @State private var presentedWidget: CustomWidget?
    #endif
    var body: some View {
        SettingsList {
            if #available(iOS 17, macOS 14, *) {
                header
                yourWidgetsSection
                WidgetTileActionDefaultsSection()
            }
            Section {
                reloadWidgetsView
            } footer: {
                Text(verbatim: L10n.SettingsDetails.Widgets.ReloadAll.description)
            }

            DebugDatabaseTransferSection(part: .customWidgets, onImportComplete: viewModel.loadWidgets)

            if #available(iOS 17, macOS 14, *) {
                Section {
                    resetAllWidgetsButton
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                // A button rather than a `Link`, which a Mac toolbar squeezes to the width of its icon.
                Button {
                    openURL(ExternalLink.customWidgetsDocumentation)
                } label: {
                    Label(L10n.About.Documentation.title, systemSymbol: .questionmarkCircle)
                }
            }
        }
        .onAppear {
            viewModel.loadWidgets()
        }
        #if targetEnvironment(macCatalyst)
        .sheet(item: $presentedWidget) { widget in
            WidgetCreationView(needsNavigationStack: true, widget: widget) {
                viewModel.loadWidgets()
            }
            .frame(minWidth: 540, minHeight: 720)
        }
        #endif
        .listTopContentMargin()
    }

    private var resetAllWidgetsButton: some View {
        Button {
            showDeleteConfirmation = true
        } label: {
            Text(verbatim: L10n.Settings.Widgets.Custom.DeleteAll.title)
        }
        .tint(.red)
        .confirmationDialog(
            L10n.Alert.Confirmation.Generic.title,
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button(role: .cancel, action: { /* no-op */ }) {
                Text(verbatim: L10n.cancelLabel)
            }

            Button(role: .destructive, action: {
                viewModel.deleteAllWidgets()
            }) {
                Text(verbatim: L10n.yesLabel)
            }
        }
    }

    private var header: some View {
        AppleLikeListTopRowHeader(
            image: nil,
            headerImageAlternativeView: AnyView(
                Image(uiImage: MaterialDesignIcons.widgetsIcon.image(
                    ofSize: .init(width: 80, height: 80),
                    color: .haPrimary
                ))
            ),
            title: L10n.Settings.Widgets.title,
            subtitle: L10n.Widgets.Custom.subtitle
        )
    }

    private var yourWidgetsSection: some View {
        Section {
            widgetsList
            #if targetEnvironment(macCatalyst)
            Button {
                presentedWidget = CustomWidget(id: UUID().uuidString, name: "", items: [])
            } label: {
                Label(L10n.Settings.Widgets.Create.title, systemSymbol: .plus)
            }
            #else
            NavigationLink(destination: {
                WidgetCreationView {
                    viewModel.loadWidgets()
                }
            }) {
                Label(L10n.Settings.Widgets.Create.title, systemSymbol: .plus)
            }
            #endif
        } header: {
            Text(verbatim: L10n.Settings.Widgets.YourWidgets.title)
        } footer: {
            Text(verbatim: L10n.Settings.Widgets.YourWidgets.footer(L10n.Widgets.Preview.Custom.title))
        }
    }

    private var widgetsList: some View {
        ForEach(viewModel.widgets, id: \.id) { widget in
            HStack {
                #if targetEnvironment(macCatalyst)
                Button {
                    presentedWidget = widget
                } label: {
                    Text(widget.name)
                }
                #else
                NavigationLink {
                    WidgetCreationView(widget: widget) {
                        viewModel.loadWidgets()
                    }
                } label: {
                    Text(widget.name)
                }
                #endif
                Spacer()
                #if targetEnvironment(macCatalyst) || os(macOS)
                Button {
                    viewModel.deleteWidget(widget)
                } label: {
                    Image(systemSymbol: .trash)
                        .foregroundStyle(.red)
                }
                .buttonStyle(.borderless)
                #endif
            }
        }
        .onDelete { indexSet in
            viewModel.deleteItem(at: indexSet)
        }
    }

    @ViewBuilder
    private var reloadWidgetsView: some View {
        Button(action: {
            viewModel.reloadWidgets()
        }, label: {
            HStack {
                Label(L10n.SettingsDetails.Widgets.ReloadAll.title, systemSymbol: .squareTextSquareFill)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if viewModel.isLoading {
                    ProgressView()
                        .progressViewStyle(.circular)
                }
            }
        })
        .listRowSeparator(.hidden)
    }
}

#Preview {
    NavigationView {
        CustomWidgetsListView()
    }
}

extension CustomWidgetsListView: SettingsScreenSearchable {
    static var settingsSearchEntries: [SettingsSearchEntry] {
        [
            SettingsSearchEntry(L10n.Settings.Widgets.YourWidgets.title),
            SettingsSearchEntry(L10n.Settings.Widgets.Create.title),
            SettingsSearchEntry(L10n.Settings.Widgets.TileActions.title),
            SettingsSearchEntry(L10n.SettingsDetails.Widgets.ReloadAll.title),
            SettingsSearchEntry(L10n.Settings.Widgets.Custom.DeleteAll.title),
        ]
    }
}
