import HADashboardRuntimeKit
import HADashboardUIKit
import SFSafeSymbols
import SwiftUI

/// "Edit dashboard" (the edit mode of `hui-root`): the user's dashboard with its views, sections, cards
/// and badges to add, edit, move, copy and delete, undo and redo in the bar, and "Done". Every edit is
/// saved as it is made, as in the frontend.
///
/// A dashboard a strategy makes asks to be taken control of first; one written in YAML says it cannot
/// be edited here. Only administrators may save a dashboard: the app offers the editor to them only, as
/// the frontend does.
public struct DashboardEditorScreen<Host: DashboardEditorHost>: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    @StateObject private var model: DashboardEditorModel

    private let urlPath: String?
    private let generator: DashboardGenerator
    private let onDone: (_ viewIndex: Int) -> Void

    /// - Parameters:
    ///   - urlPath: the dashboard's address, `nil` for the overview.
    ///   - viewIndex: the view to open on, as numbered in the configuration.
    ///   - generator: works out what a strategy draws, for the user to take control of it.
    ///   - onDone: the editor is closing on this view. The dashboard may have changed.
    public init(
        host: Host,
        urlPath: String?,
        viewIndex: Int = 0,
        strings: DashboardEditorStrings = DashboardEditorStrings(),
        clipboard: DashboardClipboard = .shared,
        generator: DashboardGenerator? = nil,
        onDone: @escaping (_ viewIndex: Int) -> Void = { _ in }
    ) {
        self.host = host
        self.urlPath = urlPath
        self.generator = generator ?? DashboardGenerator()
        self.onDone = onDone
        _model = StateObject(wrappedValue: DashboardEditorModel(
            urlPath: urlPath,
            viewIndex: viewIndex,
            clipboard: clipboard,
            strings: strings,
            store: { DashboardEditorServerStore(host: host, urlPath: $0) }
        ))
    }

    public var body: some View {
        content
            .sheet(item: $model.sheet, onDismiss: model.sheetClosed, content: sheet)
            .modifier(DashboardEditorQuestions(model: model, onLeave: leave))
            .environmentObject(model)
            .environmentObject(host.context)
            .modifier(host.surroundings())
            .task {
                await load()
            }
            .task {
                for await event in host.events(ofType: "lovelace_updated")
                    where DashboardEditorAddress.isAbout(event, urlPath: urlPath) {
                    await model.session.dashboardChanged()
                }
            }
    }

    /// What the phases show is in one stack, which stays as the dashboard is read: its bar changes with
    /// what it holds. Taking control brings a stack of its own.
    ///
    /// Each arm is erased: one type made of all of them is large.
    private var content: AnyView {
        if case let .madeByStrategy(configuration) = model.session.phase {
            AnyView(DashboardEditorTakeControl(
                host: host,
                urlPath: urlPath,
                configuration: configuration,
                generator: generator,
                strings: model.strings
            ) {
                Task {
                    await load()
                }
            })
        } else {
            AnyView(NavigationStack { page })
        }
    }

    private var page: AnyView {
        switch model.session.phase {
        case .ready:
            AnyView(editor)
        case .loading, .madeByStrategy:
            AnyView(closable(ProgressView()))
        case let .failed(message):
            AnyView(closable(failure(message)))
        case .yaml:
            AnyView(closable(
                HAAlertView(model.strings.yamlUnsupported, alertType: .warning)
                    .padding(DesignSystem.Spaces.two)
                    .frame(maxHeight: .infinity, alignment: .top)
            ))
        }
    }

    private var editor: some View {
        DashboardEditorViewContent(viewIndex: model.session.viewIndex)
            .safeAreaInset(edge: .top, spacing: .zero) {
                VStack(spacing: .zero) {
                    DashboardEditorTabs(session: model.session)
                    DashboardEditorSaveBanner(state: model.session.saveState)
                        .padding(.horizontal, DesignSystem.Spaces.two)
                        .padding(.vertical, isSaved ? .zero : DesignSystem.Spaces.one)
                        .background(.bar)
                }
            }
            .overlay(alignment: .bottom) {
                DashboardEditorToastOverlay()
            }
            .navigationTitle(model.document.title ?? model.strings.editDashboard)
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled()
            .toolbar {
                toolbar
            }
    }

    private var isSaved: Bool {
        [.saved, .saving].contains(model.session.saveState)
    }

    @ToolbarContentBuilder
    private var toolbar: some ToolbarContent {
        ToolbarItemGroup(placement: .navigationBarLeading) {
            Button {
                model.undo()
            } label: {
                Label(model.strings.undo, systemSymbol: .arrowUturnBackward)
            }
            .disabled(!model.session.history.canUndo)
            Button {
                model.redo()
            } label: {
                Label(model.strings.redo, systemSymbol: .arrowUturnForward)
            }
            .disabled(!model.session.history.canRedo)
        }
        ToolbarItem(placement: .confirmationAction) {
            ConfirmButton(model.strings.done) {
                Task {
                    if await model.canLeave() {
                        leave()
                    }
                }
            }
        }
        ToolbarItemGroup(placement: .secondaryAction) {
            Button {
                model.question = .title
            } label: {
                Label(model.strings.editTitle, systemSymbol: .pencil)
            }
            Button {
                open(DashboardsRoute.dashboardsAddress)
            } label: {
                Label(model.strings.manageDashboards, systemSymbol: .rectangleStack)
            }
            Button {
                open(DashboardsRoute.resourcesAddress)
            } label: {
                Label(model.strings.manageResources, systemSymbol: .doc)
            }
            Button {
                model.sheet = .rawConfiguration
            } label: {
                Label(host.context.strings.form.words.text("menu.raw_editor"), systemSymbol: .curlybraces)
            }
        }
    }

    private func sheet(_ sheet: DashboardEditorSheet) -> some View {
        let services = DashboardConfigServices(host: host)
        return Group {
            switch sheet {
            case let .item(item) where item.kind == .section:
                AnyView(DashboardSectionEditorSheet(item: item, model: model, services: services))
            case let .item(item):
                AnyView(DashboardItemEditorSheet(item: item, model: model, services: services))
            case let .view(index):
                AnyView(DashboardViewEditorSheet(index: index, model: model, services: services))
            case let .createSection(viewIndex):
                AnyView(DashboardCreateSectionSheet(viewIndex: viewIndex, services: services))
            case let .viewPart(part, viewIndex):
                AnyView(DashboardViewPartSheet(part: part, viewIndex: viewIndex, model: model, services: services))
            case let .move(path):
                AnyView(DashboardEditorViewPickerSheet(host: host, urlPath: urlPath, path: path))
            case .rawConfiguration:
                AnyView(DashboardRawEditorSheet(model: model))
            }
        }
        .environmentObject(model)
        .environmentObject(host.context)
    }

    private func closable(_ content: some View) -> some View {
        content
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .navigationTitle(model.strings.editDashboard)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                }
            }
    }

    private func failure(_ message: String?) -> some View {
        HAAlertView(title: model.strings.failedToLoad, alertType: .error) {
            Text(message ?? "")
        } action: {
            Button(model.strings.retry) {
                Task {
                    await load()
                }
            }
            .buttonStyle(.haCompact(appearance: .plain))
        }
        .padding(DesignSystem.Spaces.two)
        .frame(maxHeight: .infinity, alignment: .top)
    }

    private func load() async {
        let panels = try? await host.dashboards(.panels).get()
        await model.session.load(mode: DashboardEditorAddress.mode(of: urlPath, panels: panels))
    }

    /// Opens a page of the settings in the place of the editor.
    private func open(_ address: String) {
        Task {
            if await model.canLeave() {
                leave()
                host.context.perform(.navigate(path: address))
            }
        }
    }

    private func leave() {
        onDone(model.session.viewIndex)
        dismiss()
    }
}

#Preview {
    DashboardEditorScreen(
        host: DashboardEditorDemoFixtures.host(),
        urlPath: DashboardEditorDemoFixtures.urlPath
    )
}
